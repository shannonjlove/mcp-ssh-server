# ChatGPT Connectors Integration Guide

This document explains how the **MCP SSH Server** integrates with ChatGPT Custom Actions and the **sjl-mcp-filesystem** service to provide ChatGPT with remote system access and infrastructure management capabilities.

## Overview

MCP SSH Server provides:
- Remote command execution via SSH
- Remote file reading and writing
- Directory listing and navigation
- Script execution on remote systems
- System monitoring and diagnostics
- Infrastructure state queries

When combined with the **sjl-mcp-filesystem** connector, ChatGPT gains:
1. Ability to manage remote systems via SSH
2. Save remote system state to local storage
3. Create deployment scripts and configs
4. Monitor infrastructure and generate reports
5. Sync remote and local configurations

## Architecture

```
┌──────────────────────────┐
│     ChatGPT              │
└──────────┬───────────────┘
           │
           ├────────────────────────────────┬──────────────────────┐
           │                                │                      │
    ┌──────▼────────────┐          ┌────────▼────────┐    ┌───────▼──────────┐
    │ SSH MCP           │          │ GitHub MCP      │    │ SJL MCP File     │
    │ Connector         │          │ Connector       │    │ Connector        │
    │                   │          │                 │    │                  │
    │ - Execute commands│          │ - Read repos    │    │ - Read/write     │
    │ - Read/write files│          │ - Analyze code  │    │ - Backup         │
    │ - Monitor system  │          │ - Create PRs    │    │ - Search files   │
    └──────┬────────────┘          └────────┬────────┘    └───────┬──────────┘
           │                                │                      │
           ▼                                ▼                      ▼
    ┌──────────────────────┐       ┌─────────────────┐   ┌──────────────────┐
    │ SSH Servers          │       │ GitHub Repo     │   │ sjl-mcp-file     │
    │ (72.61.74.250, etc)  │       │ (github.com)    │   │ (72.61.74.250)   │
    └──────────────────────┘       └─────────────────┘   └──────────────────┘
```

## Available Tools

### SSH MCP Tools

- **execute_command** - Run remote SSH commands
- **read_remote_file** - Read files on remote system
- **write_remote_file** - Write files on remote system
- **list_remote_directory** - List remote directories
- **create_remote_directory** - Create directories on remote
- **copy_to_remote** - Copy local files to remote
- **copy_from_remote** - Copy remote files to local
- **execute_script** - Execute script files remotely
- **get_system_info** - Get remote system information
- **monitor_process** - Monitor remote processes
- And more...

### SJL MCP Filesystem Tools

- **read_file** - Read local files
- **write_file** - Write local files
- **list_directory** - List local directories
- **search_files** - Search for files
- **create_directory** - Create directories
- **get_file_info** - Get file metadata

## ChatGPT Integration

### Configuration

**SSH MCP:**
- **Base URL:** `http://localhost:8003` (local) or remote
- **Authentication:** SSH credentials or keys
- **Endpoint:** `/mcp/tools/call` or similar
- **Servers:** Configure SSH targets (VPS, Oracle, etc.)

**SJL MCP Filesystem:**
- **Base URL:** `https://72.61.74.250:8813`
- **Authentication:** Bearer Token (JWT)
- **Endpoint:** `/api/tools/call`

### Environment Setup

```bash
# SSH MCP configuration
export SSH_HOST="72.61.74.250"
export SSH_USER="root"
export SSH_KEY="/home/user/.ssh/id_rsa"
export SSH_MCP_URL="http://localhost:8003"

# Filesystem configuration
export SJL_MCP_TOKEN="Bearer YOUR-FILESYSTEM-TOKEN"

# Or in .claude/settings.json
{
  "env": {
    "SSH_HOST": "72.61.74.250",
    "SSH_USER": "root",
    "SSH_KEY": "/home/user/.ssh/id_rsa",
    "SSH_MCP_URL": "http://localhost:8003",
    "SJL_MCP_TOKEN": "Bearer YOUR-FILESYSTEM-TOKEN"
  }
}
```

## Usage Examples

### Example 1: System Diagnostics and Report

```
User: "Check the current status of the main VPS (72.61.74.250):
1. System info (CPU, memory, disk)
2. Running services
3. Network configuration
4. Active connections
Save report to /home/user/.github/infrastructure/vps-status-report.md"

ChatGPT will:
1. Use SSH MCP to execute diagnostic commands
2. Collect system information
3. Analyze status
4. Generate markdown report
5. Use sjl-mcp-filesystem to save report
6. Return summary and file path
```

### Example 2: Deploy Application

```
User: "Deploy the Phase 2 application to the VPS:
1. Clone latest code from main branch
2. Run deployment script from infrastructure/deploy/
3. Update systemd services
4. Verify deployment
Save deployment log to /var/log/phase2/deployment-latest.log"

ChatGPT will:
1. Use SSH MCP to connect to VPS
2. Execute deployment steps
3. Capture output and errors
4. Save log via sjl-mcp-filesystem
5. Return deployment status
```

### Example 3: Configuration Backup

```
User: "Backup critical VPS configuration:
1. Export database configs
2. Backup application settings
3. Save system configuration
Store in /var/lib/para-codes/vps-backup-2026-07-10.tar.gz"

ChatGPT will:
1. Use SSH MCP to read config files
2. Create tar archive on remote
3. Download archive via SSH MCP
4. Store via sjl-mcp-filesystem
5. Verify backup integrity
```

### Example 4: Service Monitoring

```
User: "Monitor critical services on the VPS and create monitoring script:
1. Check if services are running
2. Get memory and CPU usage
3. Check log files for errors
4. Generate monitoring script
Save script to /home/user/.github/infrastructure/monitor.sh"

ChatGPT will:
1. Query service status via SSH
2. Get performance metrics
3. Analyze logs
4. Generate monitoring script
5. Save via sjl-mcp-filesystem
6. Return monitoring dashboard
```

### Example 5: Infrastructure Scaling

```
User: "Prepare VPS for Phase 2 deployment:
1. Check current resources
2. Update system packages
3. Install required dependencies
4. Configure networking
Create pre-deployment checklist"

ChatGPT will:
1. Use SSH MCP for all system checks
2. Execute configuration commands
3. Verify changes
4. Generate checklist
5. Save via sjl-mcp-filesystem
```

## Command Execution Workflow

### Safe Command Execution

```
ChatGPT request
    ↓
Analyze command safety
    ↓
Require confirmation for risky operations
    ↓
Execute via SSH MCP
    ↓
Capture output and errors
    ↓
Log to sjl-mcp-filesystem
    ↓
Return results and status
```

### Deployment Workflow

```
SSH MCP (verify prerequisites)
    ↓
Execute deployment steps
    ↓
Monitor execution
    ↓
Capture logs
    ↓
Verify success
    ↓
Save results via sjl-mcp-filesystem
```

## Remote Server Configuration

### Supported Servers

Configure SSH MCP to connect to:

```
Primary VPS:
  Host: 72.61.74.250
  User: root
  Port: 22
  Key: /home/user/.ssh/id_rsa

Oracle Cloud:
  Host: [oracle-instance-ip]
  User: ubuntu
  Port: 22
  Key: /home/user/.ssh/oracle_key

Staging:
  Host: [staging-ip]
  User: ubuntu
  Port: 22
  Key: /home/user/.ssh/staging_key
```

### Connection Pooling

- Maintain persistent SSH connections
- Reuse connections for multiple commands
- Automatic reconnection on timeout
- Connection timeout: 30 seconds

## Important Directories

### VPS Structure

```
/home/user/
  ├── .github/
  │   └── infrastructure/
  │       ├── PHASE2_DEPLOY_ALL.sh
  │       ├── config/
  │       ├── deploy/
  │       └── scripts/

/var/log/
  └── phase2/
      ├── PHASE2_DEPLOYMENT_REPORT.txt
      └── deployment-logs/

/var/lib/
  └── para-codes/
      ├── configuration/
      └── generated-scripts/
```

### Local Storage (via sjl-mcp-filesystem)

```
/home/user/.github/infrastructure/
  ├── status-reports/
  ├── deployment-logs/
  ├── monitoring-configs/
  └── backup-scripts/

/var/log/phase2/
  ├── deployment-latest.log
  └── service-monitoring.log

/var/lib/para-codes/
  ├── vps-backup-*.tar.gz
  └── configuration-backups/
```

## Security Considerations

### SSH Key Management

```
SSH Private Key:
  Location: /home/user/.ssh/id_rsa
  Permissions: 600 (read-write owner only)
  Backup: Store securely
  Rotation: Every 90 days

SSH Public Key:
  Location: Remote ~/.ssh/authorized_keys
  Backup: Keep multiple copies
```

### Command Safety

**Safe Commands:**
```
✅ Query commands (status, list, get)
✅ Read-only operations
✅ System diagnostics
✅ Log inspection
```

**Require Confirmation:**
```
⚠️ Create/modify files
⚠️ Install packages
⚠️ Restart services
⚠️ Update configuration
```

**Dangerous Commands:**
```
❌ rm -rf (recursive delete)
❌ dd (disk operations)
❌ mkfs (format filesystem)
❌ Force kill critical processes
```

### Audit Logging

All SSH operations are logged:
- Executed commands
- File reads/writes
- Errors and failures
- Execution time
- User/session info

## Performance Optimization

### Connection Reuse

```
❌ Inefficient: New SSH connection for each command
✅ Efficient: Reuse connection for multiple commands
```

### Batch Operations

```
❌ Inefficient: Execute commands one by one
✅ Efficient: Create script and execute once
```

### Command Caching

```
❌ Inefficient: Re-execute expensive queries
✅ Efficient: Cache results, update periodically
```

## Troubleshooting

### "Connection Refused" Error

**Solution:**
1. Verify SSH server is running: `systemctl status ssh`
2. Check firewall: `ufw status | grep 22`
3. Test connectivity: `ssh -v user@host`
4. Verify SSH key permissions: `ls -la ~/.ssh/id_rsa`

### "Permission Denied" (SSH Key)

**Solution:**
1. Fix key permissions: `chmod 600 ~/.ssh/id_rsa`
2. Check public key in authorized_keys
3. Verify key pair matches
4. Use `-v` flag to debug

### "Command Execution Timeout"

**Solution:**
1. Check remote system load
2. Increase timeout setting
3. Split command into smaller tasks
4. Check network connectivity

### "File Not Found" (Remote)

**Solution:**
1. Verify file path is absolute
2. Check file permissions
3. Verify user has read access
4. Use `ls` command to list directory

### "Disk Space Low" (Remote)

**Solution:**
1. Check disk usage: `df -h`
2. Clean up old files
3. Archive old logs
4. Use backup/archival for large files

## Best Practices

### DO

✅ Use SSH keys (not passwords)  
✅ Require confirmation for risky ops  
✅ Backup critical configs  
✅ Test in staging first  
✅ Monitor deployment progress  
✅ Keep SSH keys secure  
✅ Rotate credentials regularly  
✅ Document all changes  

### DON'T

❌ Execute untrusted commands  
❌ Skip confirmation prompts  
❌ Share SSH keys  
❌ Commit keys to version control  
❌ Deploy directly to production  
❌ Ignore error messages  
❌ Overwrite critical files  
❌ Leave default passwords  

## Integration Examples

### Automated Daily Health Check

```bash
#!/bin/bash
# Run daily at 2 AM via cron

SSH_CMD="ssh -i /home/user/.ssh/id_rsa root@72.61.74.250"
DATE=$(date +%Y-%m-%d)

# Collect system metrics
$SSH_CMD "uname -a > /tmp/health-${DATE}.txt"
$SSH_CMD "free -h >> /tmp/health-${DATE}.txt"
$SSH_CMD "df -h >> /tmp/health-${DATE}.txt"

# Copy to local storage
scp -i /home/user/.ssh/id_rsa \
  root@72.61.74.250:/tmp/health-${DATE}.txt \
  /var/lib/para-codes/health-reports/
```

### Deployment Validation

```bash
#!/bin/bash
# Validate deployment before rollout

# Check service status
ssh -i /home/user/.ssh/id_rsa root@72.61.74.250 \
  "systemctl status phase2-app"

# Check application health
ssh -i /home/user/.ssh/id_rsa root@72.61.74.250 \
  "curl -s localhost:8080/health"

# Verify configuration
ssh -i /home/user/.ssh/id_rsa root@72.61.74.250 \
  "cat /etc/phase2/config.json | jq"
```

## Documentation References

- **SSH MCP Server:** See README.md in this project
- **GitHub MCP:** See github-mcp-server directory
- **SJL MCP Filesystem:** See `.github/connectors/chatgpt/` directory
- **ChatGPT Setup:** See `.github/connectors/chatgpt/chatgpt-instructions.md`

## Support

For issues:
1. Verify SSH connectivity and keys
2. Test SSH connection manually
3. Check SSH MCP service status
4. Review service logs
5. Contact infrastructure team

---

**Last Updated:** July 10, 2026  
**Part of:** claude/chatgpt-connectors-write-access-agtyc7 branch
