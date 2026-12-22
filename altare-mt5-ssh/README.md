# Altare MT5 SSH control image

Extends `lanzara/lxde-metatrader5` with SSH key-only access and PowerShell control commands. It retains RDP on container port 3389 and adds SSH on container port 28006.

## Build and publish

1. Create a GitHub repository and upload every file in this folder.
2. Open Actions and enable GitHub Actions if prompted.
3. Run **Build and publish MT5 SSH image** (or push to `main`).
4. After success, open the `mt5-ssh` package under GitHub Profile → Packages → Package settings and set visibility to **Public** so Altare can pull it without registry credentials.

Image: `ghcr.io/YOUR_GITHUB_USERNAME/mt5-ssh:latest`

## Update existing Altare app (do not create a new app)

- Image: `ghcr.io/YOUR_GITHUB_USERNAME/mt5-ssh:latest`
- Primary port: keep `3389` and existing RDP allocation.
- Data folder: keep exactly `/home/trader/.mt5`.
- Start command: blank.
- Automatic updates: off.
- Keep the existing `TRADER_PASS`.
- Add `SSH_PORT` = `28006`.
- Add `SSH_AUTHORIZED_KEY` = the one-line public key from `C:\\Users\\YOURNAME\\.ssh\\altare_mt5.pub`.

Keep the second Network allocation `nl-ams03.altare.global:28006`. The SSH daemon listens on `0.0.0.0:28006`. Do not change the primary RDP allocation.

## Windows PowerShell commands

After redeploying the existing Altare app with the new image:

```powershell
ssh -i "$env:USERPROFILE\\.ssh\\altare_mt5" -o IdentitiesOnly=yes -p 28006 trader@nl-ams03.altare.global "mt5-status"
ssh -i "$env:USERPROFILE\\.ssh\\altare_mt5" -o IdentitiesOnly=yes -p 28006 trader@nl-ams03.altare.global "mt5-start"
ssh -i "$env:USERPROFILE\\.ssh\\altare_mt5" -o IdentitiesOnly=yes -p 28006 trader@nl-ams03.altare.global "mt5-logs"
ssh -i "$env:USERPROFILE\\.ssh\\altare_mt5" -o IdentitiesOnly=yes -p 28006 trader@nl-ams03.altare.global "mt5-stop"
```

## Security

- SSH allows public-key authentication only.
- Password authentication and root SSH login are disabled.
- Never upload the private key `altare_mt5`; only the `.pub` public key belongs in `SSH_AUTHORIZED_KEY`.
- RDP remains protected separately by `TRADER_PASS`.
- Test on a broker demo account before enabling live EAs.

## Persistence

Keep Altare's data folder exactly `/home/trader/.mt5`. It contains MT5, account settings, EAs and terminal data.
