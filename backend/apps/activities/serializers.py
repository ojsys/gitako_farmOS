from __future__ import annotations

from rest_framework import serializers

from .models import Activity


class _PointField(serializers.Field):
    """{lat, lng} ↔ PostGIS Point."""

    def to_representation(self, value):
        if value is None:
            return None
        return {"lat": value.y, "lng": value.x}

    def to_internal_value(self, data):
        if data is None:
            return None
        from django.contrib.gis.geos import Point
        try:
            return Point(float(data["lng"]), float(data["lat"]), srid=4326)
        except (KeyError, ValueError, TypeError) as exc:
            raise serializers.ValidationError(f"Invalid point: {exc}") from exc


class ActivitySerializer(serializers.ModelSerializer):
    gps_point = _PointField(required=False, allow_null=True)
    actor_user_phone = serializers.SerializerMethodField()
    performed_by_label = serializers.SerializerMethodField()

    class Meta:
        model = Activity
        fields = (
            "id", "enterprise", "tenant_id", "type",
            "actor_user", "actor_user_phone",
            "performed_by", "performed_by_label",
            "occurred_at", "weather", "gps_point", "photo_keys", "cost_kobo",
            "notes", "attrs",
            "approved_at", "approved_by", "created_at", "updated_at",
        )
        read_only_fields = (
            "id", "tenant_id", "actor_user", "actor_user_phone",
            "performed_by_label",
            "approved_at", "approved_by", "created_at", "updated_at",
        )

    def get_actor_user_phone(self, obj):
        return obj.actor_user.phone if obj.actor_user_id else None

    def get_performed_by_label(self, obj):
        u = obj.performed_by
        if not u:
            return None
        return u.full_name or u.phone or u.email or ""
