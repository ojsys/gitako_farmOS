"""Phone-OTP authentication endpoints.

Flow:
  1. Client POSTs phone to /api/auth/otp/request → server issues OTP, sends via SMS.
  2. Client POSTs phone + code to /api/auth/otp/verify → server returns JWT pair.
  3. Refresh via /api/auth/token/refresh (standard SimpleJWT view).
"""
from __future__ import annotations

from datetime import timedelta

from django.conf import settings
from django.db import transaction
from django.utils import timezone
from drf_spectacular.utils import extend_schema
from rest_framework import status
from rest_framework.permissions import AllowAny, IsAuthenticated
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken

from .models import OtpCode, User
from .serializers import (
    MeSerializer,
    OtpRequestSerializer,
    OtpVerifySerializer,
    TokenPairSerializer,
)
from .sms import get_provider

MAX_ATTEMPTS = 5


class OtpRequestView(APIView):
    permission_classes = [AllowAny]

    @extend_schema(request=OtpRequestSerializer, responses={202: None})
    def post(self, request):
        ser = OtpRequestSerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        phone = ser.validated_data["phone"]

        window_start = timezone.now() - timedelta(hours=1)
        recent = OtpCode.objects.filter(phone=phone, created_at__gte=window_start).count()
        if recent >= settings.GITAKO["OTP_RATE_LIMIT_PER_HOUR"]:
            return Response(
                {"detail": "Too many OTP requests. Try again later."},
                status=status.HTTP_429_TOO_MANY_REQUESTS,
            )

        otp = OtpCode.issue(phone=phone)
        get_provider().send_otp(phone=phone, code=otp.code)
        return Response(status=status.HTTP_202_ACCEPTED)


class OtpVerifyView(APIView):
    permission_classes = [AllowAny]

    @extend_schema(request=OtpVerifySerializer, responses={200: TokenPairSerializer})
    def post(self, request):
        ser = OtpVerifySerializer(data=request.data)
        ser.is_valid(raise_exception=True)
        phone = ser.validated_data["phone"]
        code = ser.validated_data["code"]

        otp = (
            OtpCode.objects.filter(phone=phone, purpose=OtpCode.PURPOSE_LOGIN)
            .order_by("-created_at")
            .first()
        )
        if otp is None or otp.is_consumed or otp.is_expired:
            return Response({"detail": "Invalid or expired code."}, status=status.HTTP_400_BAD_REQUEST)

        if otp.attempts >= MAX_ATTEMPTS:
            return Response(
                {"detail": "Too many attempts. Request a new code."},
                status=status.HTTP_429_TOO_MANY_REQUESTS,
            )

        if otp.code != code:
            otp.attempts += 1
            otp.save(update_fields=["attempts"])
            return Response({"detail": "Invalid or expired code."}, status=status.HTTP_400_BAD_REQUEST)

        with transaction.atomic():
            otp.mark_consumed()
            user, created = User.objects.get_or_create(phone=phone)
            if not user.is_active:
                return Response({"detail": "Account disabled."}, status=status.HTTP_403_FORBIDDEN)
            user.last_login = timezone.now()
            user.save(update_fields=["last_login"])

        refresh = RefreshToken.for_user(user)
        payload = {
            "access": str(refresh.access_token),
            "refresh": str(refresh),
            "user_id": str(user.id),
            "is_new_user": created,
        }
        return Response(TokenPairSerializer(payload).data)


class MeView(APIView):
    permission_classes = [IsAuthenticated]

    @extend_schema(responses={200: MeSerializer})
    def get(self, request):
        return Response(MeSerializer(request.user).data)

    @extend_schema(request=MeSerializer, responses={200: MeSerializer})
    def patch(self, request):
        ser = MeSerializer(data=request.data, partial=True)
        ser.is_valid(raise_exception=True)
        user = request.user
        for field in ("full_name", "email", "preferred_language"):
            if field in ser.validated_data:
                setattr(user, field, ser.validated_data[field])
        user.save()
        return Response(MeSerializer(user).data)
