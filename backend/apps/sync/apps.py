from django.apps import AppConfig


class SyncConfig(AppConfig):
    name = "apps.sync"
    label = "sync"
    default_auto_field = "django.db.models.BigAutoField"

    def ready(self) -> None:
        from . import registry
        from .models import SyncNote, SyncTag

        registry.register("sync_note", SyncNote, writable_fields=("title", "body"))
        registry.register("sync_tag", SyncTag, writable_fields=("name", "color"))
