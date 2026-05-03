# ADPot 

> **Defensive Active Directory hardening & deception dashboard**

ADPot is a customizable Active Directory honeypot platform that uses deception to detect attackers early. Deploy decoys, traps, and honeytokens through a simple web interface integrated with SIEM.

---

## Features

- **Central control plane** — toggle multiple AD hardening and deception controls from one place
- **User-scoped configuration** — some controls apply per-AD-user
- **Honeytoken deployment** — generate and deploy honeytokens with a target email/address
- **SIEM integration** — one-click link to open your SIEM dashboard
---

##  UI Tabs

| Tab | Scope | Description |
|---|---|---|
| **Attacks** | Global + Per-user | Simulate attack techniques  |
| **Decoys** | Global + Per-user | Apply behavioral restrictions |
| **CVE** | Global | Control exposure to known vulnerability mitigations |
| **Enumeration** | Global | Restrict enumeration methods |
| **Old Protocols** | Global | Activate legacy protocol misconfigurations |
| **Honeytokens** | Global | Deploy fake resources that trigger an alert if accessed |
| **SIEM** | — | Opens your SIEM dashboard URL in a new tab |

---

##  Prerequisites

| Requirement | Purpose |
|---|---|
| Node.js + npm | React frontend |
| Python 3 | Flask API (runs on Linux or Windows) |
| Go | Honeytoken compilation |
| Windows host (WinRM enabled) | Target machine for AD configuration |

---

## Installation & Setup

### Step 1 — Copy `ps_attacks.ps1` to the Windows host

The script `ps_attacks.ps1` (included in this repo) must be transferred to the Windows/AD machine that will connect over WinRM.

### Step 2 — Configure `connection.json`

Open **`server/config/connection.json`** and fill in every field marked below:

```json
{
  "scheme": "http",
  "host": "YOUR_WINRM_HOST",
  "port": 5985,
  "path": "wsman",
  "ps_attacks_path": "ps_attacks.ps1_PATH",
  "username": "YOUR_USERNAME",
  "password": "YOUR_PASSWORD",
  "transport": "ntlm",
  "siem_url": "http://YOUR_SIEM_HOST:8000"
}
```

### Step 3 — Start the Flask API (backend)

```bash
cd server
python3 -m venv .venv
source .venv/bin/activate       # Windows: .venv\Scripts\activate
pip install -r requirements.txt
python3 app.py
```

The API will be available at `http://localhost:5000`.

### Step 4 — Start the React UI (frontend)

In a separate terminal from the repo root:

```bash
npm install
npm start
```

The dashboard will open at `http://localhost:3000` and will call the API on port `5000`.

### Step 5 — Build honeytokens (optional)

Honeytoken functionality requires Go. Compile `canary.go` before using the Honeytokens tab:

```bash
cd server
go build canary.go
```

## Live Demo

https://stellar-lolly-81fb77.netlify.app/
