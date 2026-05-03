import json
import os
from dataclasses import dataclass
from typing import Optional

import winrm


@dataclass(frozen=True)
class WinRMConnection:
    scheme: str
    host: str
    port: int
    path: str
    ps_attacks_path: str
    username: str
    password: str
    transport: str = "ntlm"
    siem_url: Optional[str] = None

    @property
    def endpoint(self) -> str:
        p = self.path.lstrip("/")
        return f"{self.scheme}://{self.host}:{self.port}/{p}"


def _config_file_path() -> str:
    return os.path.join(os.path.dirname(__file__), "connection.json")


def load_winrm_connection(config_path: Optional[str] = None) -> WinRMConnection:
    """
    Loads WinRM connection details from `server/config/connection.json`.
    Fallback: environment variables (WINRM_HOST, WINRM_USERNAME, WINRM_PASSWORD, ...).
    """
    path = config_path or _config_file_path()

    if os.path.exists(path):
        with open(path, "r", encoding="utf-8") as f:
            data = json.load(f)
        return WinRMConnection(
            scheme=data.get("scheme", "http"),
            host=data["host"],
            port=int(data.get("port", 5985)),
            path=data.get("path", "wsman"),
            ps_attacks_path=data.get(
                "ps_attacks_path", r"C:\Users\Administrator\Documents\ps_attacks.ps1"
            ),
            username=data["username"],
            password=data["password"],
            transport=data.get("transport", "ntlm"),
            siem_url=data.get("siem_url") or None,
        )

    # Env fallback (useful for deployment/CI)
    host = os.environ.get("WINRM_HOST")
    username = os.environ.get("WINRM_USERNAME")
    password = os.environ.get("WINRM_PASSWORD")
    if host and username and password:
        return WinRMConnection(
            scheme=os.environ.get("WINRM_SCHEME", "http"),
            host=host,
            port=int(os.environ.get("WINRM_PORT", "5985")),
            path=os.environ.get("WINRM_PATH", "wsman"),
            ps_attacks_path=os.environ.get(
                "PS_ATTACKS_PATH", r"C:\Users\Administrator\Documents\ps_attacks.ps1"
            ),
            username=username,
            password=password,
            transport=os.environ.get("WINRM_TRANSPORT", "ntlm"),
            siem_url=os.environ.get("SIEM_URL") or None,
        )

    raise FileNotFoundError(
        f"Missing WinRM connection config. Create `{path}` with your host, credentials, "
        "paths, and optional `siem_url`, or set WINRM_HOST/WINRM_USERNAME/WINRM_PASSWORD "
        "environment variables."
    )


def create_winrm_session(config_path: Optional[str] = None) -> winrm.Session:
    conn = load_winrm_connection(config_path)
    return winrm.Session(
        conn.endpoint,
        auth=(conn.username, conn.password),
        transport=conn.transport,
    )


def get_ps_attacks_dot_source(config_path: Optional[str] = None) -> str:

    conn = load_winrm_connection(config_path)
    return f'. "{conn.ps_attacks_path}"'

