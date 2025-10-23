#!/bin/bash

# WordPress Development Environment Setup Script
# This script sets up a WordPress development environment with Warden

set -e

echo "🚀 Setting up WordPress development environment with Warden..."

# Check if Warden is installed
if ! command -v warden &> /dev/null; then
    echo "❌ Warden is not installed. Please install Warden first:"
    echo "   https://warden.dev/"
    exit 1
fi

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "❌ Docker is not running. Please start Docker first."
    exit 1
fi

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo "📝 Creating .env file from template..."
    cp wordpress.env .env
    echo "✅ .env file created. Please review and customize as needed."
else
    echo "✅ .env file already exists."
fi

# Generate WordPress security keys
echo "🔐 Generating WordPress security keys..."
if command -v wp &> /dev/null; then
    KEYS=$(wp config generate-salts --extra)
    echo "Generated security keys:"
    echo "$KEYS"
    echo ""
    echo "Please update your .env file with these keys."
else
    echo "⚠️  WordPress CLI not found. Please install wp-cli or generate keys manually:"
    echo "   https://api.wordpress.org/secret-key/1.1/salt/"
fi

# Start Warden environment
echo "🐳 Starting Warden environment..."
warden env up -d

# Wait for services to be ready
echo "⏳ Waiting for services to be ready..."
sleep 10

# Check if services are running
echo "🔍 Checking service status..."
warden env ps

# Download WordPress if not present
if [ ! -f "wp-config.php" ] || [ ! -d "wp-admin" ]; then
    echo "📥 Downloading WordPress..."
    warden shell -c "cd /var/www/html && wp core download --force"
    echo "✅ WordPress downloaded."
else
    echo "✅ WordPress already present."
fi

# Create wp-config.php if it doesn't exist
if [ ! -f "wp-config.php" ]; then
    echo "⚙️  Creating wp-config.php..."
    warden shell -c "cd /var/www/html && wp config create --dbname=wordpress --dbuser=wordpress --dbpass=wordpress --dbhost=mysql --force"
    echo "✅ wp-config.php created."
fi

# Check if WordPress is installed
if ! warden shell -c "cd /var/www/html && wp core is-installed" 2>/dev/null; then
    echo "🔧 Installing WordPress..."
    warden shell -c "cd /var/www/html && wp core install --url='http://mesman.test' --title='Mesman WordPress' --admin_user='admin' --admin_password='admin' --admin_email='admin@mesman.test'"
    echo "✅ WordPress installed successfully!"
    echo ""
    echo "🎉 WordPress is ready!"
    echo "   Website: http://mesman.test"
    echo "   Admin: http://mesman.test/wp-admin"
    echo "   Username: admin"
    echo "   Password: admin"
else
    echo "✅ WordPress is already installed."
fi

# Display service URLs
echo ""
echo "🌐 Service URLs:"
echo "   WordPress: http://mesman.test"
echo "   Admin: http://mesman.test/wp-admin"
echo "   phpMyAdmin: http://mesman.test:8080"
echo "   MailHog: http://mesman.test:8025"
echo "   Elasticsearch: http://mesman.test:9200"

# Display useful commands
echo ""
echo "🛠️  Useful commands:"
echo "   Start environment: warden env up"
echo "   Stop environment: warden env down"
echo "   View logs: warden env logs"
echo "   Access shell: warden shell"
echo "   Restart services: warden env restart"

echo ""
echo "✅ Setup complete! Happy coding! 🎉"
