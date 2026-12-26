# Rapport — Examen Kubernetes

- **Auteur** : <nom>
- **Date** : <date>
- **Environnement** : Minikube <version>, kubectl <version>, driver <docker/kvm/...>, OS <...>

## 1. Introduction

Objectif du projet et périmètre réalisé (phases traitées, phases non traitées).

| Phase | Statut | Remarques |
|-------|--------|-----------|
| 1 — Kubernetes Core | <fait / partiel> | |
| 2 — Observabilité | <...> | |
| 3 — Vault | <...> | |
| 4 — Ingress & HTTPS | <...> | |
| 5 — Logs | <...> | |

## 2. Architecture finale

Schéma (ASCII, Mermaid ou image dans `images/`) :

```
Utilisateur
   │
   ▼
[Service frontend-service :80] ──► Pods frontend (nginx)
                                        │  BACKEND_URL
                                        ▼
                         [Service backend-service :80 → 8000] ──► Pods backend (FastAPI)
                                                                       │  DB_HOST
                                                                       ▼
                                          [Service postgres :5432] (namespace db) ──► Pod postgres ──► PVC db-pv-claim
```

Description des namespaces :

| Namespace | Contenu |
|-----------|---------|
| `todolist` | Deployments backend/frontend, Services, ConfigMaps, Secret, ServiceAccount, Role, RoleBinding |
| `db` | Deployment postgres, Service, PVC, Secret |

## 3. Phase 1 — Kubernetes Core

### 3.1 Images Docker
- Commandes de build et de chargement (`minikube image load`).
- Politique de pull choisie (`imagePullPolicy`) et pourquoi.

### 3.2 Namespaces
- Pourquoi deux namespaces séparés (isolation app / base de données).

### 3.3 Deployments et Services
- Nombre de réplicas choisi et justification.
- Services ClusterIP : ports (`port` / `targetPort`) et pourquoi `BACKEND_URL` pointe sur `backend-service:80`.

### 3.4 Probes
- `livenessProbe` sur `/health`, `readinessProbe` sur `/ready` : rôle de chacune.
- Comportement observé quand la base est indisponible (`/ready` → 503).

### 3.5 Ressources
- Requests/limits par conteneur (valeurs de l'énoncé) et conséquences (QoS, OOMKilled, throttling).

### 3.6 Configuration (ConfigMap / Secret)
- Quelles variables dans quel objet, et pourquoi.
- Limite des Secrets Kubernetes (base64, non chiffrés au repos) et mesures prises.

### 3.7 ServiceAccount et RBAC
- Rôle minimal (`create` sur `pods`), principe du moindre privilège.
- Vérification : `kubectl auth can-i create pods --as=system:serviceaccount:todolist:app-sa -n todolist`.

### 3.8 Base de données
- **Choix** : <PostgreSQL / CockroachDB> et justification.
- Variables d'environnement `POSTGRES_*` issues d'un Secret.
- Volume monté sur `/var/lib/postgresql/data`, `PGDATA` en sous-dossier (`lost+found`).
- `strategy: Recreate` (PVC `ReadWriteOnce`).
- Accès inter-namespaces via `postgres.db.svc.cluster.local`.

### 3.9 Initialisation de la base
- Commandes `kubectl cp` / `kubectl exec` utilisées pour `init_db.py`.

### 3.10 Validation

| Critère | Commande | Résultat | Capture |
|---------|----------|----------|---------|
| Application accessible | | | `images/...` |
| `/ready` retourne 503 si DB indisponible | | | |
| Pas de secret en clair | | | |
| Pods démarrés avec probes | `kubectl get pods -A` | | |
| Ressources définies | `kubectl describe pod ...` | | |
| Bouton « Créer un pod de test » | | | |
| Persistance des données (suppression du pod DB) | | | |

## 4. Phase 2 — Observabilité
<décisions, CRD utilisés (ServiceMonitor, PrometheusRule...), captures — ou « non traité »>

## 5. Phase 3 — Vault
<...>

## 6. Phase 4 — Ingress & HTTPS
<décisions, CRD cert-manager (Issuer, Certificate...) — ou « non traité »>

## 7. Phase 5 — Logs
<...>

## 8. CRD utilisés

| CRD | Origine | Rôle | Où |
|-----|---------|------|----|
| <ex: Certificate> | cert-manager | | |
| <ex: ServiceMonitor> | Prometheus Operator | | |

(Phase 1 seule : aucun CRD.)

## 9. Limites liées à Minikube
- Cluster à un seul nœud : les réplicas ne donnent pas de vraie haute disponibilité.
- StorageClass `standard` (hostPath) : non répliqué, lié au nœud.
- Images locales (`image load`) : pas de registry.
- Ressources limitées de la machine hôte.
- Accès externe : `minikube tunnel` / `port-forward` nécessaire.

## 10. Problèmes rencontrés et solutions

| Problème | Cause | Solution |
|----------|-------|----------|
| | | |

## 11. Bonus (si traités)
<...>

## 12. Conclusion
Bilan, ce qui reste à améliorer.

## Annexes
- Arborescence des manifests.
- Ordre d'application :
  ```bash
  kubectl apply -f manifests/namespaces/
  kubectl apply -f manifests/database/
  kubectl apply -f manifests/service_account.yml
  kubectl apply -f manifests/backend/ -f manifests/frontend/
  ```
