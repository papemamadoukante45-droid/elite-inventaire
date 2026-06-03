# elite-inventaire
Application mobile de gestion de stock et backend Django pour le suivi en temps réel.


## 📋 Documentation de l'API (Backend Django)

L'application **Elite Inventaire** utilise une API REST pour synchroniser les données entre le mobile et le serveur.

### Points d'accès (Endpoints) principaux :

| Méthode | Route | Description |
| :--- | :--- | :--- |
| `GET` | `/api/inventaire/` | Récupère la liste complète des stocks. |
| `POST` | `/api/inventaire/add/` | Ajoute un nouvel article au stock. |
| `PUT` | `/api/inventaire/update/<id>/` | Met à jour une quantité spécifique. |
| `DELETE` | `/api/inventaire/delete/<id>/` | Supprime un article du système. |

### 🚀 Prochaines étapes de développement
- [ ] Finalisation de l'intégration Flutter (`dossier lib`).
- [ ] Mise en place de l'authentification sécurisée.
- [ ] Génération de rapports de performance mensuels.

- [ ] ---
## 📱 Interface Mobile (Flutter)
- Architecture complète dans le dossier `/lib`.
- Gestion des états avec Providers.
- Services API intégrés pour la communication avec le backend Django.
