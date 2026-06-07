# NexusChat 💬

> Serveur de chat temps réel inspiré de Messenger, alliant systèmes réseaux et sécurité.

---

## 📖 Description

**NexusChat** est un projet personnel de développement d'un serveur de chat temps réel, conçu pour approfondir les notions de **systèmes réseaux** et de **sécurité applicative**. Il permet à plusieurs utilisateurs de communiquer en temps réel, à la manière d'une application de messagerie moderne comme Messenger.

Le projet couvre l'ensemble de la stack : du protocole WebSocket au frontend, en passant par l'authentification sécurisée et le déploiement conteneurisé.

---

## ✨ Fonctionnalités

- 🔄 **Messagerie temps réel** via WebSocket (Socket.IO)
- 🔐 **Authentification sécurisée** (JWT + bcrypt)
- 💬 **Conversations privées** (1-to-1) et **groupes**
- 👁️ **Statut de présence** (en ligne, hors ligne, en train d'écrire...)
- 📜 **Historique des messages** persisté en base de données
- ✅ **Accusés de réception** (envoyé, lu)
- 🛡️ **Sécurité renforcée** (TLS, protection XSS, rate limiting)

---

## 🛠️ Stack technique

| Couche | Technologie |
| -------------------------- | ----------------------- |
| **Backend** | Node.js + Express |
| **Temps réel** | Socket.IO |
| **Frontend** | HTML / CSS / JavaScript |
| **Base de données** | PostgreSQL |
| **Cache / Sessions** | Redis |
| **Authentification** | JWT |
| **Reverse proxy** | Nginx |
| **Conteneurisation** | Docker + Docker Compose |

---

## 📁 Structure du projet

```bash
NexusChat/
├── server/
│   ├── index.js              # Point d'entrée du serveur
│   ├── routes/               # Routes HTTP (API REST)
│   ├── sockets/              # Gestionnaires d'événements Socket.IO
│   ├── models/               # Modèles de données (PostgreSQL)
│   └── middleware/           # Auth, validation, rate limiting
├── client/
│   ├── index.html
│   ├── app.js
│   └── style.css
├── docker-compose.yml
├── nginx.conf
└── README.md
```

---

## 🚀 Installation

### Prérequis

- [Node.js](https://nodejs.org/) v18+
- [Docker](https://www.docker.com/) & Docker Compose
- [Git](https://git-scm.com/)

### Lancer le projet

```bash
# Cloner le repo
git clone https://github.com/ton-username/NexusChat.git
cd NexusChat

# Installer les dépendances
npm install

# Copier et configurer les variables d'environnement
cp .env.example .env

# Lancer les services (PostgreSQL, Redis, serveur)
docker-compose up -d

# Démarrer le serveur en mode développement
npm run dev
```

L'application sera accessible sur `http://localhost:3000`.

---

## 🔒 Sécurité

NexusChat implémente les bonnes pratiques de sécurité suivantes :

| Menace          | Contre-mesure                                   |
| --------------- | ----------------------------------------------- |
| Injection SQL   | Requêtes paramétrées / ORM                      |
| XSS             | Échappement des sorties, headers CSP            |
| Brute force     | Rate limiting sur les routes d'authentification |
| Tokens volés    | Expiration courte + refresh tokens              |
| Écoute réseau   | TLS obligatoire (HTTPS + WSS)                   |

---

## 🗺️ Roadmap

- [X] Architecture de base du projet
- [ ] Serveur WebSocket fonctionnel
- [ ] Système d'authentification JWT
- [ ] Messagerie temps réel
- [ ] Historique des messages
- [ ] Statut de présence
- [ ] Chiffrement TLS
- [ ] Dockerisation complète
- [ ] Déploiement sur GitLab auto-hébergé (Proxmox)

---

## 📄 Licence

Ce projet est à usage personnel et éducatif.

---

## ✍ Auteur

Créé et maintenu par Samuel PONCIN CHAPERON

---

*Projet développé en parallèle de [SysRes](https://github.com/poncincs/sysres) — scripts réseau et système.*
