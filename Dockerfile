FROM php:8.4-apache

# Installer les extensions PHP nécessaires à Laravel + PostgreSQL (Supabase)
RUN apt-get update && apt-get install -y \
    git unzip libzip-dev libonig-dev libpq-dev \
    && docker-php-ext-install zip mbstring pdo_pgsql

# Activer mod_rewrite d'Apache
RUN a2enmod rewrite

# Définir le dossier public comme racine Apache
ENV APACHE_DOCUMENT_ROOT /var/www/html/public
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf
RUN sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf

# Installer Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Copier le projet
WORKDIR /var/www/html
COPY . .

# Installer les dépendances Laravel et donner les droits
RUN composer install --no-dev --optimize-autoloader
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

# Démarrer Apache et lancer les migrations sur le port de Render
CMD sed -i "s/80/${PORT:-80}/g" /etc/apache2/ports.conf /etc/apache2/sites-available/000-default.conf && php artisan migrate --force && apache2-foreground
