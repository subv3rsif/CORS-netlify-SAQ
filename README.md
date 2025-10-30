# 🚀 Netlify Functions Proxy pour SAQ

**Solution complète pour gérer le CORS avec Netlify Functions**

## 📦 Contenu du package

```
saq-netlify-functions/
├── README.md                          # Ce fichier
├── DEPLOY_NETLIFY.md                  # Guide détaillé de déploiement
├── netlify.toml                       # Configuration Netlify
├── .env.example                       # Template variables d'environnement
├── test_netlify_functions.sh          # Script de test automatique
├── netlify/
│   └── functions/
│       ├── start.js                   # POST /api/start
│       ├── scan.js                    # POST /api/scan
│       ├── answer.js                  # POST /api/answer
│       └── artworks.js                # GET /api/artworks
└── public/
    └── index.html                     # Page de test HTML
```

## 🎯 Solution au problème CORS

Les Netlify Functions agissent comme un **proxy** entre ta PWA et ton API n8n.

**Avant** (CORS ❌) :
```
PWA → n8n (erreur OPTIONS)
```

**Après** (CORS ✅) :
```
PWA → Netlify Function → n8n
```

## ⚡ Démarrage rapide (5 minutes)

### 1️⃣ Copier les fichiers dans ton repo

```bash
cd /chemin/vers/saq
cp -r /chemin/vers/netlify .
cp netlify.toml .
cp .env.example .
cp test_netlify_functions.sh .
```

### 2️⃣ Commit & Push

```bash
git add .
git commit -m "feat: add Netlify Functions proxy"
git push origin main
```

### 3️⃣ Déployer sur Netlify

**Option A : Depuis GitHub (recommandé)**
1. Va sur https://app.netlify.com/start
2. Connecte ton repo `subv3rsif/saq`
3. Deploy !

**Option B : CLI**
```bash
npm install -g netlify-cli
netlify login
netlify init
netlify deploy --prod
```

### 4️⃣ Configurer la variable d'environnement

Dans Netlify :
1. Site settings → Environment variables
2. Ajoute : `N8N_BASE` = `https://n8n.stereogram.me/webhook`
3. Sauvegarde et redéploie

### 5️⃣ Tester

```bash
# Remplace par ton URL Netlify
./test_netlify_functions.sh https://saq-123456.netlify.app
```

## 📚 Documentation complète

Voir [DEPLOY_NETLIFY.md](DEPLOY_NETLIFY.md) pour le guide détaillé.

## 🔗 URLs importantes

- **n8n** : https://n8n.stereogram.me/webhook
- **GitHub** : https://github.com/subv3rsif/saq
- **Netlify** : (à définir après déploiement)

## ✅ Checklist

- [ ] Fichiers copiés dans le repo
- [ ] Commit + push sur GitHub
- [ ] Site créé sur Netlify
- [ ] Variable `N8N_BASE` configurée
- [ ] Tests passent ✅

## 🐛 Problèmes courants

### Erreur "Function not found"
→ Vérifie que `netlify/functions/` est bien dans ton repo

### Erreur "N8N_BASE is not defined"
→ Ajoute la variable dans Netlify → Site settings → Environment variables

### CORS persiste
→ Vérifie que les headers CORS sont configurés dans n8n

## 📞 Support

- Netlify Docs : https://docs.netlify.com/functions/overview/
- N8n Docs : https://docs.n8n.io/

---

**Créé par Claude-SAQuest** 🤖  
30 octobre 2025
