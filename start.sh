#!/bin/sh
# Sobe o back no Render: migra o banco, garante o admin, liga o agendador e o servidor.
set -e

php artisan package:discover --ansi
php artisan config:cache
php artisan route:cache
php artisan migrate --force
php artisan db:seed --force || echo "Seed falhou (confira ADMIN_EMAIL/ADMIN_PASSWORD); seguindo mesmo assim."

# reconciliações do routes/console.php (rodam enquanto o container estiver acordado)
php artisan schedule:work > /dev/null 2>&1 &

PHP_CLI_SERVER_WORKERS=4 exec php artisan serve --host 0.0.0.0 --port "${PORT:-10000}"
