#!/usr/bin/env bash
# Installation de kube-prometheus-stack (Phase 2 - travail 1)
# À lancer depuis n'importe où : le script se place dans son propre dossier.
set -euo pipefail
cd "$(dirname "$0")"

# 1. Repo Helm prometheus-community
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts --force-update
helm repo update

# 2. Installation (ou mise à jour) dans le namespace monitoring
helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \
  --namespace monitoring --create-namespace \
  -f prometheus-values.yml \
  --wait --timeout 10m

# 3. Vérification : tous les pods doivent être Running
kubectl get pods -n monitoring

# 4. Mot de passe admin de Grafana
echo "Mot de passe Grafana :"
kubectl get secret prometheus-grafana -n monitoring \
  -o jsonpath="{.data.admin-password}" | base64 -d; echo

# 5. Accès (à lancer dans deux terminaux séparés) :
#   kubectl port-forward svc/prometheus-grafana 3000:80 -n monitoring
#   kubectl port-forward svc/prometheus-kube-prometheus-prometheus 9090:9090 -n monitoring
# Grafana : http://localhost:3000 (utilisateur : admin)
# Prometheus : http://localhost:9090
