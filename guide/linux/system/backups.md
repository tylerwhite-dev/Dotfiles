# Backups

## Timeshift scheduled snapshots

If scheduled snapshots are missing on a system that uses `cronie`, enable and start the scheduler.

```bash
sudo systemctl enable --now cronie.service
```
