"""SMS provider abstraction.

Dev default: console provider (logs the code). Production: Termii. Wire the
provider via the GITAKO['SMS_PROVIDER'] setting.
"""
from __future__ import annotations

import logging
from typing import Protocol

import requests
from django.conf import settings

log = logging.getLogger("gitako.sms")


class SmsProvider(Protocol):
    def send_otp(self, *, phone: str, code: str) -> None: ...


class ConsoleSmsProvider:
    def send_otp(self, *, phone: str, code: str) -> None:
        log.info("OTP %s for %s (dev console provider)", code, phone)


class TermiiSmsProvider:
    BASE_URL = "https://api.ng.termii.com"

    def send_otp(self, *, phone: str, code: str) -> None:
        cfg = settings.GITAKO
        if not cfg["TERMII_API_KEY"]:
            log.warning("Termii API key not configured; falling back to console")
            ConsoleSmsProvider().send_otp(phone=phone, code=code)
            return
        resp = requests.post(
            f"{self.BASE_URL}/api/sms/send",
            json={
                "to": phone,
                "from": cfg["TERMII_SENDER_ID"],
                "sms": f"Your Gitako code is {code}. It expires in 5 minutes.",
                "type": "plain",
                "channel": "generic",
                "api_key": cfg["TERMII_API_KEY"],
            },
            timeout=10,
        )
        resp.raise_for_status()


def get_provider() -> SmsProvider:
    name = settings.GITAKO["SMS_PROVIDER"]
    if name == "termii":
        return TermiiSmsProvider()
    return ConsoleSmsProvider()
