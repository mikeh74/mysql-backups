# Mysql Backups setup

## Backup User

Recommended to create a dedicated user for backups

```sql
CREATE USER 'backup'@'localhost' IDENTIFIED BY 'strong-password';
GRANT SELECT, SHOW VIEW, LOCK TABLES, EVENT, TRIGGER
ON *.* TO 'backup'@'localhost';
FLUSH PRIVILEGES;
```

Create a config file:

```
# ~/.my.cnf
[client]
user=backup
password=strong-password
host=localhost
```

Update permissions:

```bash
chmod 600 ~/.my.cnf
```

## Move main backup script

```
mv ./mysql-backup.sh /usr/local/sbin/mysql-backup.sh
chmod 750 /usr/local/sbin/mysql-backup.sh
```

## Add cron job

Edit crontab with `crontab -e`

Add this line to the cron tab for the user:

```
30 2 * * * /usr/local/sbin/mysql-backup.sh >> /var/log/mysql-backup.log 2>&1

```
