# Guide de développement — Serveur de Chat temps réel

> Projet personnel alliant systèmes réseaux et sécurité, inspiré de Messenger (Meta).

---

## Sommaire

- [Guide de développement — Serveur de Chat temps réel](#guide-de-développement--serveur-de-chat-temps-réel)
  - [Sommaire](#sommaire)
  - [1. Analyse des technologies](#1-analyse-des-technologies)
    - [PHP/JS : bon point de départ, mais avec des limites](#phpjs--bon-point-de-départ-mais-avec-des-limites)
  - [2. Stack recommandée](#2-stack-recommandée)
  - [3. Phase 1 — Fondations réseau](#3-phase-1--fondations-réseau)
    - [Étapes](#étapes)
    - [Exemple de structure de projet](#exemple-de-structure-de-projet)
  - [4. Phase 2 — Authentification \& sécurité](#4-phase-2--authentification--sécurité)
    - [Étapes](#étapes-1)
    - [Points clés](#points-clés)
  - [5. Phase 3 — Fonctionnalités chat](#5-phase-3--fonctionnalités-chat)
    - [Étapes](#étapes-2)
    - [Modèle de données simplifié](#modèle-de-données-simplifié)
  - [6. Phase 4 — Sécurité avancée](#6-phase-4--sécurité-avancée)
    - [Étapes](#étapes-3)
    - [Checklist sécurité minimale](#checklist-sécurité-minimale)
  - [7. Phase 5 — Scalabilité \& déploiement](#7-phase-5--scalabilité--déploiement)
    - [Étapes](#étapes-4)
    - [Configuration Nginx minimale (WebSocket)](#configuration-nginx-minimale-websocket)
  - [8. Conseil pratique](#8-conseil-pratique)

---

## 1. Analyse des technologies

### PHP/JS : bon point de départ, mais avec des limites

PHP a été conçu pour des requêtes HTTP classiques (**stateless**). Pour un chat en temps réel, il rencontre des difficultés : chaque message nécessite soit du **polling** (requêtes répétées, très coûteux en ressources), soit des hacks comme le **long-polling**. Ce n'est pas son terrain de jeu naturel.

Les principales limitations de PHP pour ce type de projet :

- Modèle de traitement synchrone et bloquant par défaut
- Pas de gestion native des connexions persistantes WebSocket
- Consommation mémoire élevée pour de nombreuses connexions simultanées
- Écosystème limité pour le temps réel (Ratchet existe, mais peu maintenu)

---

## 2. Stack recommandée

| Couche | Technologie | Pourquoi |
| --- | --- | --- |
| **Backend** | **Node.js** (ou Go) | Natif async, parfait pour les connexions persistantes WebSocket |
| **Temps réel** | **Socket.IO** (sur Node.js) | Abstraction WebSocket robuste, gestion des rooms, reconnexion auto |
| **Frontend** | **Vanilla JS ou React** | Compatible avec l'existant en JS |
| **Base de données** | **PostgreSQL + Redis** | Postgres pour l'historique, Redis pour les sessions et la présence en ligne |
| **Authentification** | **JWT** | Stateless, parfaitement adapté aux WebSockets |
| **Reverse proxy** | **Nginx** | Terminaison TLS, load balancing |

> **Note :** Si tu souhaites absolument rester en PHP, **Ratchet** permet de faire du WebSocket, mais la communauté et les ressources sont bien plus limitées que l'écosystème Node.js.

---

## 3. Phase 1 — Fondations réseau

L'objectif de cette phase est de poser les bases de la communication en temps réel.

### Étapes

- [ ] Initialiser un projet Node.js avec Express et Socket.IO
- [ ] Mettre en place un serveur WebSocket fonctionnel
- [ ] Gérer les événements de **connexion** et **déconnexion** des clients
- [ ] Implémenter un système de **rooms** (canaux de discussion)
- [ ] Tester la communication avec un client HTML minimal

### Exemple de structure de projet

```bash
/server
  ├── index.js          # Point d'entrée, config Express + Socket.IO
  ├── routes/           # Routes HTTP (API REST)
  ├── sockets/          # Gestionnaires d'événements Socket.IO
  ├── models/           # Modèles de données (PostgreSQL)
  └── middleware/       # Auth, validation, rate limiting
/client
  ├── index.html
  ├── app.js
  └── style.css
```

---

## 4. Phase 2 — Authentification & sécurité

### Étapes

- [ ] Système d'inscription et de connexion
- [ ] Hachage des mots de passe avec **bcrypt**
- [ ] Génération et validation de **tokens JWT**
- [ ] Middleware d'authentification sur les routes HTTP **et** les sockets
- [ ] Protection basique : rate limiting, sanitisation des inputs

### Points clés

```bash
Flux d'authentification :
  1. L'utilisateur s'authentifie via HTTP (POST /login)
  2. Le serveur retourne un JWT signé
  3. Le client envoie ce token lors de la connexion WebSocket
  4. Le middleware valide le token avant d'autoriser l'accès aux rooms
```

---

## 5. Phase 3 — Fonctionnalités chat

### Étapes

- [ ] Envoi et réception de messages en temps réel (texte)
- [ ] Persistance de l'historique des messages en base de données
- [ ] Statut de présence : **en ligne**, **hors ligne**, **en train d'écrire...**
- [ ] Conversations privées **1-to-1**
- [ ] Conversations de groupe (rooms multi-utilisateurs)
- [ ] Accusés de réception (message envoyé, message lu)

### Modèle de données simplifié

```sql
-- Utilisateurs
users (id, username, email, password_hash, created_at)

-- Conversations
conversations (id, type[direct|group], name, created_at)

-- Participants
participants (user_id, conversation_id, joined_at)

-- Messages
messages (id, conversation_id, sender_id, content, created_at, read_at)
```

---

## 6. Phase 4 — Sécurité avancée

### Étapes

- [ ] Chiffrement des communications en transit (**TLS/SSL**)
- [ ] Validation et échappement de tous les contenus entrants (protection **XSS**, **injections SQL**)
- [ ] Gestion des sessions et **révocation des tokens JWT**
- [ ] Mise en place de logs et audit des événements sensibles
- [ ] Protection contre les attaques **DoS** (limitation de débit par utilisateur)
- [ ] (Optionnel) Chiffrement de bout en bout (**E2E**) des messages

### Checklist sécurité minimale

| Menace | Contre-mesure |
| --- | --- |
| Injection SQL | Requêtes paramétrées / ORM |
| XSS | Échappement des sorties, CSP headers |
| CSRF | Tokens CSRF ou SameSite cookies |
| Brute force | Rate limiting sur les routes d'auth |
| Tokens volés | Expiration courte + refresh tokens |
| Écoute réseau | TLS obligatoire (HTTPS + WSS) |

---

## 7. Phase 5 — Scalabilité & déploiement

### Étapes

- [ ] Configuration d'un reverse proxy **Nginx** (HTTPS, WebSocket upgrade)
- [ ] Obtention d'un certificat SSL/TLS avec **Let's Encrypt** (Certbot)
- [ ] **Dockerisation** du projet (Node.js, PostgreSQL, Redis)
- [ ] Gestion multi-instances avec **Redis Pub/Sub** pour synchroniser les messages entre serveurs
- [ ] Mise en place d'un fichier `docker-compose.yml` pour l'environnement complet

### Configuration Nginx minimale (WebSocket)

```nginx
server {
    listen 443 ssl;
    server_name tonchat.example.com;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
    }
}
```

---

## 8. Conseil pratique

**Garde ton frontend JavaScript** — il est tout à fait adapté et aucune migration n'est nécessaire de ce côté.

Pour le backend, **migrer vers Node.js** est fortement recommandé pour ce type de projet :

- Même langage côté client et serveur → transition douce
- Écosystème très riche : Socket.IO, Express, Prisma, etc.
- Documentation abondante pour exactement ce cas d'usage
- Performances nettement supérieures à PHP pour les connexions persistantes

---

*Document généré dans le cadre d'un projet personnel de développement d'un serveur de chat temps réel.*
