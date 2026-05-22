from __future__ import annotations

import re

from rest_framework import serializers

PHONE_RE = re.compile(r"^\+?[1-9]\d{7,14}$")


class OtpRequestSerializer(serializers.Serializer):
    phone = serializers.CharField()

    def validate_phone(self, value: str) -> str:
        if not PHONE_RE.match(value):
            raise serializers.ValidationError("Enter a valid E.164-style phone number.")
        return value


class OtpVerifySerializer(serializers.Serializer):
    phone = serializers.CharField()
    code = serializers.CharField()

    def validate_phone(self, value: str) -> str:
        if not PHONE_RE.match(value):
            raise serializers.ValidationError("Enter a valid E.164-style phone number.")
        return value


class TokenPairSerializer(serializers.Serializer):
    access = serializers.CharField()
    refresh = serializers.CharField()
    user_id = serializers.UUIDField()
    is_new_user = serializers.BooleanField()


class MeSerializer(serializers.Serializer):
    id = serializers.UUIDField(read_only=True)
    phone = serializers.CharField(read_only=True)
    full_name = serializers.CharField(required=False, allow_blank=True)
    email = serializers.EmailField(required=False, allow_blank=True, allow_null=True)
    preferred_language = serializers.CharField(required=False)
