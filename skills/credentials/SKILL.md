---
name: credentials
description: >-
  Instructions for handling API keys and credentials safely, verifying their presence, and prompting the user to add them if missing using a safe protocol.
metadata:
  publisher: google
---

# Safe Credentials Protocol

Many skills need API keys or other credentials to function or access higher rate limits. This skill defines the standard safe protocol for verifying and prompting for them without leaking keys into agent context or conversation history.

## Safe Verification (No Leaks)

As soon as a skill needing a credential looks relevant to the user's request, you **MUST** immediately verify whether it is present in `.env` (typically `~/.env` in the home directory, or the project root) — **before doing any other work** for that skill.

**CRITICAL**: verify presence *without* printing the value to the terminal or reading it into your context.

```bash
grep -sq "^CREDENTIAL_NAME=" ~/.env
```

Replace `CREDENTIAL_NAME` with the actual name required by the calling skill (e.g. `ALPHAGENOME_API_KEY`, `USER_EMAIL`). The `-s` flag makes the command work cleanly even if `~/.env` does not exist yet.

- **Exit code 0**: credential is present — proceed.
- **Any non-zero exit code** (missing credential, or `.env` does not exist): credential is missing — see the prompt template below.

> [!CRITICAL] If verification fails, you **MUST NOT** attempt to execute any tools or scripts from the calling skill, nor conclude the turn by simply reporting the missing key. You **MUST IMMEDIATELY** generate the terminal command from the template below and prompt the user to run it. The template command creates the `.env` file if it does not exist.

**NEVER** run `cat ~/.env`, `grep "VAR" ~/.env` (without `-q`), `echo $VAR`, or `printenv` to check credentials.

## Prompting the User to Add Credentials

If a credential is missing, do **NOT** ask the user to paste it into the chat — that leaks the value into context and conversation history. Generate a terminal command from the template below for the user to run.

**CRITICAL**: before presenting the command, replace `CREDENTIAL_NAME` with the actual variable name needed and `ENV_FILE` with the resolved literal `.env` path (usually `~/.env`). Also give the registration link/instructions from the calling skill so the user knows how to obtain the value. Tell the user their typing will be hidden (`read -s`).

```bash
printf "Enter CREDENTIAL_NAME (typing hidden): " && read -s val && echo && echo "CREDENTIAL_NAME=$val" >> "ENV_FILE" && echo "Saved."
```

## Running Scripts Requiring Credentials

Helper scripts in the calling skills load credentials automatically from `.env` using `dotenv`. Do **NOT** manually read keys, export them to the shell, or pass them as CLI arguments. Once verified present via the safe protocol above, simply run the script directly — it loads the credential automatically.
