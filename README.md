# WordPress Development Environment with Warden

This project provides a complete WordPress development environment using Warden, a Docker-based development environment for Magento and other PHP applications.

## Prerequisites

- [Docker](https://www.docker.com/get-started) installed and running
- [Warden](https://warden.dev/) installed
- [Composer](https://getcomposer.org/) (for WordPress dependencies)

## Quick Start

1. **Clone and navigate to the project:**
   ```bash
   cd /Users/lex/Webshops/mesman
   ```

2. **Start the Warden environment:**
   ```bash
   warden env up
   ```

3. **Install WordPress:**
   ```bash
   # Download WordPress
   warden shell
   cd /var/www/html
   wp core download
   
   # Configure database
   wp config create --dbname=wordpress --dbuser=wordpress --dbpass=wordpress --dbhost=mysql
   
   # Install WordPress
   wp core install --url="http://mesman.test" --title="Mesman WordPress" --admin_user="admin" --admin_password="admin" --admin_email="admin@mesman.test"
   ```

4. **Access your WordPress site:**
   - Website: http://mesman.test
   - Admin: http://mesman.test/wp-admin
   - phpMyAdmin: http://mesman.test:8080
   - MailHog: http://mesman.test:8025

## Services Included

### Core Services
- **Nginx** (Port 80/443) - Web server with WordPress-optimized configuration
- **PHP-FPM 8.1** - PHP processing with WordPress-specific settings
- **MySQL 8.0** (Port 3306) - Database server
- **Redis** (Port 6379) - Object caching and session storage

### Development Tools
- **phpMyAdmin** (Port 8080) - Database management interface
- **MailHog** (Port 8025) - Email testing tool
- **Elasticsearch** (Port 9200) - Search engine (optional)

## Configuration

### Environment Variables
Copy `wordpress.env` to `.env` and customize as needed:
```bash
cp wordpress.env .env
```

Key configuration options:
- `WP_HOME` - WordPress home URL
- `WP_SITEURL` - WordPress site URL
- `DB_*` - Database connection settings
- `WP_DEBUG` - Enable/disable debugging
- `WP_MEMORY_LIMIT` - PHP memory limit

### WordPress Configuration
The `wp-config.php` file is automatically configured to use environment variables. Key features:
- Environment-based configuration
- Redis object caching support
- SMTP mail configuration
- Security hardening
- Performance optimizations

## Development Workflow

### Starting the Environment
```bash
# Start all services
warden env up

# Start in background
warden env up -d

# View logs
warden env logs

# Stop services
warden env down
```

### Working with WordPress
```bash
# Access the container
warden shell

# Install WordPress CLI
curl -O https://raw.githubusercontent.com/wp-cli/wp-cli/gh-pages/phar/wp-cli.phar
chmod +x wp-cli.phar
mv wp-cli.phar /usr/local/bin/wp

# Common WordPress CLI commands
wp plugin list
wp theme list
wp user list
wp db export backup.sql
```

### Database Management
- **phpMyAdmin**: http://mesman.test:8080
  - Username: `wordpress`
  - Password: `wordpress`
- **Direct MySQL**: `mysql -h mysql -u wordpress -p wordpress`

### Email Testing
- **MailHog Interface**: http://mesman.test:8025
- All outgoing emails are captured for testing

## File Structure

```
mesman/
├── .warden/
│   └── warden-env.yml          # Warden environment configuration
├── docker/
│   ├── nginx/
│   │   ├── nginx.conf          # Nginx main configuration
│   │   └── conf.d/
│   │       └── default.conf    # WordPress-specific Nginx config
│   ├── php/
│   │   ├── php.ini             # PHP configuration
│   │   └── php-fpm.conf        # PHP-FPM configuration
│   └── mysql/
│       └── my.cnf              # MySQL configuration
├── docker-compose.yml          # Docker Compose configuration
├── wp-config.php               # WordPress configuration
├── wordpress.env               # Environment variables template
└── README.md                   # This file
```

## Performance Optimization

### Caching
- **Redis Object Cache**: Configured for WordPress object caching
- **Nginx FastCGI Cache**: Page caching for improved performance
- **Static File Caching**: Optimized caching headers for assets

### PHP Optimization
- **OPcache**: Enabled with optimized settings
- **Memory Limit**: Set to 256M for WordPress
- **Execution Time**: Increased to 300 seconds for large operations

### Database Optimization
- **MySQL 8.0**: Latest version with performance improvements
- **InnoDB**: Optimized buffer pool settings
- **Query Cache**: Enabled for frequently accessed data

## Security Features

### WordPress Security
- **File Editing Disabled**: Prevents code editing from admin
- **Security Headers**: XSS protection, content type sniffing prevention
- **Rate Limiting**: Protection against brute force attacks
- **File Access Restrictions**: Blocks access to sensitive files

### Container Security
- **Non-root User**: PHP-FPM runs as www-data
- **Network Isolation**: Services communicate through Docker networks
- **Volume Security**: Proper file permissions and ownership

## Troubleshooting

### Common Issues

1. **Services won't start:**
   ```bash
   warden env down
   warden env up
   ```

2. **Database connection issues:**
   - Check if MySQL container is running: `warden env ps`
   - Verify database credentials in `.env`

3. **File permission issues:**
   ```bash
   warden shell
   chown -R www-data:www-data /var/www/html
   chmod -R 755 /var/www/html
   ```

4. **WordPress installation issues:**
   - Ensure database is accessible
   - Check `wp-config.php` configuration
   - Verify file permissions

### Logs and Debugging
```bash
# View all service logs
warden env logs

# View specific service logs
warden env logs nginx
warden env logs php-fpm
warden env logs mysql

# Access container for debugging
warden shell
```

### Performance Monitoring
- **Nginx Access Logs**: `/var/log/nginx/access.log`
- **PHP Error Logs**: `/var/log/php_errors.log`
- **MySQL Slow Query Log**: `/var/log/mysql/slow.log`

## Development Tips

### WordPress Development
1. **Use WordPress CLI**: Install plugins, themes, and manage content via CLI
2. **Enable Debug Mode**: Set `WP_DEBUG=true` in `.env` for development
3. **Use Redis Caching**: Install Redis object cache plugin for better performance
4. **Database Backups**: Regular database exports for safety

### Code Quality
1. **PHP Standards**: Follow WordPress coding standards
2. **Security**: Regular security updates and vulnerability scanning
3. **Performance**: Monitor and optimize database queries
4. **Testing**: Use staging environment for testing changes

## Production Deployment

### Pre-deployment Checklist
- [ ] Disable debug mode (`WP_DEBUG=false`)
- [ ] Update security keys
- [ ] Optimize database
- [ ] Configure proper caching
- [ ] Set up SSL certificates
- [ ] Configure backup strategy

### Environment Differences
- Production should use external database
- Configure proper SMTP settings
- Set up monitoring and logging
- Implement security hardening

## Support

For issues and questions:
1. Check the troubleshooting section above
2. Review Warden documentation: https://warden.dev/
3. WordPress documentation: https://wordpress.org/support/
4. Docker documentation: https://docs.docker.com/

## License

This project is for development purposes. WordPress is licensed under GPL v2 or later.
