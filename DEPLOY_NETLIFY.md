# 🚀 Guide de déploiement Netlify Functions pour SAQ

Ce guide explique comment déployer les **Netlify Functions** comme proxy CORS pour ton API n8n.

---

## 📋 Prérequis

- ✅ Compte Netlify (gratuit) : https://app.netlify.com/signup
- ✅ Git installé
- ✅ n8n déjà configuré avec CORS headers sur : `https://n8n.stereogram.me/webhook`

---

## 🎯 Architecture

```
┌─────────────┐         ┌──────────────────┐         ┌─────────┐
│   PWA       │ ────▶   │ Netlify Function │ ────▶   │   n8n   │
│  (browser)  │  CORS   │    (proxy)       │   OK    │ webhook │
└─────────────┘   OK    └──────────────────┘         └─────────┘
```

**Avantage** : Netlify Functions gère automatiquement les requêtes OPTIONS (preflight CORS) ! 🎉

---

## 📦 Étape 1 : Préparer les fichiers

Tu as déjà ces fichiers :

```
ton-projet/
├── netlify.toml                    # Config Netlify
├── .env.example                    # Template variables
└── netlify/
    └── functions/
        ├── start.js                # POST /api/start
        ├── scan.js                 # POST /api/scan
        ├── answer.js               # POST /api/answer
        └── artworks.js             # GET /api/artworks
```

### Copier dans ton projet GitHub

1. **Clone ton repo** (si pas déjà fait) :
```bash
git clone https://github.com/subv3rsif/saq.git
cd saq
```

2. **Copie les fichiers Netlify** :
```bash
# Crée le dossier functions si nécessaire
mkdir -p netlify/functions

# Copie tous les fichiers générés par Claude
cp /chemin/vers/netlify.toml .
cp /chemin/vers/.env.example .
cp /chemin/vers/netlify/functions/*.js netlify/functions/
```

3. **Commit et push** :
```bash
git add netlify.toml .env.example netlify/
git commit -m "feat: add Netlify Functions proxy for n8n API"
git push origin main
```

---

## 🌐 Étape 2 : Déployer sur Netlify

### Option A : Depuis GitHub (recommandé)

1. **Va sur Netlify** : https://app.netlify.com/start
2. **Connecte ton repo GitHub** : `subv3rsif/saq`
3. **Configure** :
   - **Build command** : (laisse vide)
   - **Publish directory** : `public` (ou laisse vide)
   - **Functions directory** : `netlify/functions` (détecté automatiquement)
4. **Clique sur "Deploy"**

### Option B : Avec Netlify CLI

```bash
# Installe la CLI Netlify
npm install -g netlify-cli

# Authentifie-toi
netlify login

# Initialise le site
netlify init

# Déploie
netlify deploy --prod
```

---

## 🔐 Étape 3 : Configurer les variables d'environnement

1. **Va dans ton site Netlify** : https://app.netlify.com
2. **Site settings** → **Environment variables**
3. **Ajoute** :
   - **Key** : `N8N_BASE`
   - **Value** : `https://n8n.stereogram.me/webhook`
4. **Sauvegarde**
5. **Redéploie** (Deploys → Trigger deploy)

---

## 🧪 Étape 4 : Tester les endpoints

Une fois déployé, ton site aura une URL genre :
```
https://saq-123456.netlify.app
```

### Tests avec cURL

```bash
# Variable pour ton URL Netlify
export NETLIFY_URL="https://saq-123456.netlify.app"

# Test 1: Start Run
curl -X POST "$NETLIFY_URL/api/start" \
  -H "Content-Type: application/json" \
  -d '{
    "device_uuid": "test-device-001",
    "pseudo": "TestUser",
    "loop": "centre_nord"
  }' | jq .

# Test 2: Get Artworks
curl -X GET "$NETLIFY_URL/api/artworks?loop=centre_nord" | jq .

# Test 3: Scan (remplace RUN_ID par le run_id obtenu au test 1)
curl -X POST "$NETLIFY_URL/api/scan" \
  -H "Content-Type: application/json" \
  -d '{
    "run_id": "RUN_XXX",
    "tag_id": "NFC_001"
  }' | jq .

# Test 4: Answer (remplace les IDs par les vrais)
curl -X POST "$NETLIFY_URL/api/answer" \
  -H "Content-Type: application/json" \
  -d '{
    "run_id": "RUN_XXX",
    "artwork_id": 43,
    "enigma_id": 7,
    "answer": "test"
  }' | jq .
```

---

## 🔗 Étape 5 : Mettre à jour ton PWA Next.js

Dans ton projet Next.js, met à jour `.env.local` :

```bash
# Avant (proxy Next.js)
# NEXT_PUBLIC_API_BASE=http://localhost:3000/api/saq

# Après (Netlify Functions)
NEXT_PUBLIC_API_BASE=https://saq-123456.netlify.app/api
```

**Important** : Remplace `saq-123456.netlify.app` par ton URL Netlify réelle !

---

## 🐛 Dépannage

### ❌ Erreur : "Function not found"
- **Cause** : Les fonctions ne sont pas déployées
- **Solution** : Vérifie que le dossier `netlify/functions` existe dans ton repo

### ❌ Erreur : "N8N_BASE is not defined"
- **Cause** : Variable d'environnement manquante
- **Solution** : Ajoute `N8N_BASE` dans Netlify → Site settings → Environment variables

### ❌ Erreur CORS persiste
- **Cause** : Headers CORS manquants dans n8n
- **Solution** : Vérifie que CHAQUE workflow n8n a les headers CORS configurés

### ❌ Erreur 404 depuis n8n
- **Cause** : Les workflows n8n ne sont pas actifs
- **Solution** : Active tous les workflows dans n8n (toggle en haut à droite)

---

## 📊 Monitoring

### Logs en temps réel

```bash
netlify functions:log
```

### Voir les déploiements

```bash
netlify open
```

---

## ✅ Checklist de déploiement

- [ ] Fichiers Netlify copiés dans le repo
- [ ] Commit + push sur GitHub
- [ ] Site créé sur Netlify
- [ ] Variable `N8N_BASE` configurée
- [ ] Site déployé avec succès
- [ ] Tests cURL passent ✅
- [ ] `.env.local` de Next.js mis à jour
- [ ] PWA fonctionne avec Netlify Functions

---

## 🎉 Prochaines étapes

Une fois les Netlify Functions validées :

1. **Déployer la PWA Next.js** sur Vercel/Netlify
2. **Importer toutes les œuvres** dans Baserow
3. **Tester les 4 boucles** (nord, centre_nord, centre_sud, sud)
4. **Configurer les NFC tags** physiques
5. **Lancement officiel** ! 🚀

---

## 📞 Besoin d'aide ?

- Netlify Docs : https://docs.netlify.com/functions/overview/
- Support Netlify : https://answers.netlify.com/
- N8n Docs : https://docs.n8n.io/

---

**Créé par Claude-SAQuest** 🤖
Version : 1.0 - 30 octobre 2025
