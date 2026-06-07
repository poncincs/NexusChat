#!/bin/bash

# =============================================================
#  NexusChat — Script de déploiement
#  Usage : ./deploy.sh
#  A exécuter sur la VM Debian depuis /var/www/NexusChat
# =============================================================

# Couleurs pour les logs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Nom du processus PM2
APP_NAME="nexuschat"

# Répertoire du projet
PROJECT_DIR="/var/www/NexusChat"

# ─────────────────────────────────────────────
# Fonctions utilitaires
# ─────────────────────────────────────────────

log_info()    { echo -e "${BLUE}[INFO]${NC}  $1"; }
log_success() { echo -e "${GREEN}[OK]${NC}    $1"; }
log_warning() { echo -e "${YELLOW}[WARN]${NC}  $1"; }
log_error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# ─────────────────────────────────────────────
# Vérifications préalables
# ─────────────────────────────────────────────

echo ""
echo -e "${BLUE}======================================${NC}"
echo -e "${BLUE}   NexusChat — Déploiement            ${NC}"
echo -e "${BLUE}======================================${NC}"
echo ""

# Vérifier qu'on est dans le bon répertoire
if [ ! -f "$PROJECT_DIR/package.json" ]; then
    log_error "package.json introuvable. Vérifiez que le projet est bien dans $PROJECT_DIR"
fi

cd "$PROJECT_DIR" || log_error "Impossible d'accéder à $PROJECT_DIR"

# Vérifier que git est disponible
command -v git &>/dev/null || log_error "git n'est pas installé"

# Vérifier que npm est disponible
command -v npm &>/dev/null || log_error "npm n'est pas installé"

# Vérifier que pm2 est disponible
command -v pm2 &>/dev/null || log_error "pm2 n'est pas installé (npm install -g pm2)"

# ─────────────────────────────────────────────
# Étape 1 — Récupérer les dernières modifications
# ─────────────────────────────────────────────

log_info "Récupération des modifications depuis GitHub..."

git fetch origin || log_error "Impossible de contacter GitHub. Vérifiez la connexion."

LOCAL=$(git rev-parse HEAD)
REMOTE=$(git rev-parse origin/main)

if [ "$LOCAL" = "$REMOTE" ]; then
    log_warning "Aucune nouvelle modification détectée. Déploiement annulé."
    echo ""
    exit 0
fi

git pull origin main || log_error "Échec du git pull"
log_success "Code mis à jour"

# ─────────────────────────────────────────────
# Étape 2 — Installer les dépendances si besoin
# ─────────────────────────────────────────────

log_info "Vérification des dépendances npm..."

if git diff HEAD@{1} HEAD --name-only | grep -q "package.json"; then
    log_info "package.json modifié, installation des dépendances..."
    npm install --production || log_error "Échec de npm install"
    log_success "Dépendances installées"
else
    log_success "Aucune nouvelle dépendance détectée"
fi

# ─────────────────────────────────────────────
# Étape 3 — Redémarrer le serveur avec PM2
# ─────────────────────────────────────────────

log_info "Redémarrage de NexusChat via PM2..."

if pm2 list | grep -q "$APP_NAME"; then
    pm2 restart "$APP_NAME" || log_error "Échec du redémarrage PM2"
    log_success "Serveur redémarré"
else
    log_warning "Processus PM2 '$APP_NAME' introuvable, démarrage initial..."
    pm2 start server/index.js --name "$APP_NAME" || log_error "Échec du démarrage PM2"
    pm2 save
    log_success "Serveur démarré et sauvegardé dans PM2"
fi

# ─────────────────────────────────────────────
# Étape 4 — Vérification finale
# ─────────────────────────────────────────────

log_info "Vérification de l'état du serveur..."
sleep 2  # Laisser le temps à Node.js de démarrer

STATUS=$(pm2 list | grep "$APP_NAME" | awk '{print $18}')

if [ "$STATUS" = "online" ]; then
    log_success "NexusChat est en ligne ✓"
else
    log_warning "Statut PM2 : $STATUS — vérifiez les logs avec : pm2 logs $APP_NAME"
fi

# ─────────────────────────────────────────────
# Résumé
# ─────────────────────────────────────────────

echo ""
echo -e "${GREEN}======================================${NC}"
echo -e "${GREEN}   Déploiement terminé avec succès !  ${NC}"
echo -e "${GREEN}======================================${NC}"
echo ""
echo -e "  Commit déployé : ${BLUE}$(git rev-parse --short HEAD)${NC}"
echo -e "  Logs           : ${BLUE}pm2 logs $APP_NAME${NC}"
echo -e "  Statut         : ${BLUE}pm2 status${NC}"
echo ""
