# System Environment Reference

Use this reference with [Changes and system environment](../SKILL.md#23-changes-and-system-environment) when changing the host environment, installing a service, configuring startup, or uninstalling software.

## Project-local environment

- Install dependencies in the project, for example in `node_modules/`, `.venv/`, or `vendor/`. Do not install global packages, change global PATH, write to the Windows Registry, or modify system-wide configuration.
- Point caches at the project using settings such as `PIP_CACHE_DIR` or npm's `cache` option. Keep generated cache files out of the user directory.
- Scope environment variables to the project or current process. Keep user-level and system-level variables unchanged.
- Record the intended system changes and how to undo them before making them. Include both in the delivery notes.

## Machine-level installations

- Use **one installation root per application**. On Linux, use `/opt/<name>` or `~/.local/share/<name>`. On Windows, use `%LOCALAPPDATA%\<name>`. Keep code, configuration, logs, data, and the virtual environment under that root.
- Keep application files together instead of spreading them across `/etc`, `/usr/local/bin`, `/var/log`, and `~/`. If `/usr/local/bin` is needed, put only one symlink to the entry point there.
- When the system requires a registration file, such as a systemd unit, keep it to **one file** that points back to the installation root through an absolute path or symlink. Use a timer only when scheduled execution is needed.
- Uninstallation should require removing the installation root and undoing its registration. If anything remains, state what remains and why in the delivery notes.

## Linux startup

- Register each application **once**. Use one systemd service unit, with one timer if scheduled execution is needed. Keep the service's work in the same unit.
- Before registering the app, check systemd, cron, `/etc/rc.local`, `/etc/profile.d`, `~/.bashrc`, and `~/.config/autostart`. Reuse or replace an existing registration to avoid duplicate starts.
- Keep the unit's execution directive to one line, for example `ExecStart=/opt/<name>/bin/<name> start`. Handle application logic, environment setup, and startup sequencing in the entry point.
- Have the entry point support `start|stop|status|restart`. Reuse it for boot, manual operation, and uninstallation.
- If you use cron, keep one entry and call the same entry point. Choose either cron's `@reboot` or systemd for boot startup.
- In the delivery notes, identify the registration file, the unit to disable with `systemctl disable`, the cron entry to remove, and the directory to remove, as applicable.

## Windows startup

- Register a single startup mechanism per application. Choose either a service or a scheduled task.
- Check the Startup folder, `HKCU\...\Run`, and Task Scheduler for existing registrations. Prefer a scheduled task where suitable because it can be inspected, disabled, and logged.
- Point the service or task to the same entry-point `.ps1` or `.exe`. Keep the path and arguments in one place.
- Provide the exact `schtasks /delete` or `sc delete` command in the delivery notes.

## Filing high-impact system changes

Any operation with significant or persistent impact on the host **must be filed** under `<registry>/system-changes/` (or included in full in the delivery notes when `~/.reuseresource/` is absent).

- **Operations that require filing:**
  - Modifying user-level or system-level `PATH` or persistent environment variables.
  - Editing the Windows Registry, `/etc/`, `hosts`, firewall, proxy, or system-wide service/network configuration.
  - Creating, modifying, or removing startup entries (Windows services, scheduled tasks, Startup/Run keys, systemd units, cron jobs).
  - Installing, upgrading, or uninstalling machine-level software, drivers, runtimes, or global packages (`winget`, `choco`, `msiexec`, `apt`, `brew`, `npm -g`, etc.).
  - Changing host permissions/ACLs, user groups, disk mounts, global symlinks, or performing irreversible system-level cleanup/migration.
- **File naming:** `<registry>/system-changes/YYYYMMDD-HHMMSS-<short-topic>.md` (lowercase kebab-case). Never overwrite or delete historical records.
- **Required fields** (format defined in `<registry>/README.md`): `Date`, `Recorded By`, `Category`, `Operation`, `Impact Scope`, `Before State` (original values or backup path), `Rollback` (runnable undo commands, plus any irreversible parts and recovery options), and `Status` (`Applied` / `Rolled Back` / `Partially Reverted`).
- **Lifecycle:** State impact and rollback before executing; write the filing record immediately after execution (only the main agent writes; pure read-only tasks do not write); report the filed path in the delivery notes. When a change is later reverted, append a rollback note and update `Status: Rolled Back` instead of deleting the file.
