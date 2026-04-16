# 🚀 Three-Tier Application on OpenShift Local (CRC)

A production-style **three-tier microservices architecture** deployed on **OpenShift Local (CRC)** using native OpenShift primitives such as BuildConfig, ImageStreams, Routes, StatefulSets, Persistent Volumes, Secrets, and HPA.

This project demonstrates how to design, build, and deploy a full-stack application using **OpenShift best practices**.

---

## 🏗️ Architecture Overview

User  
  │  
  ▼  
OpenShift Route (Ingress)  
  │  
  ▼  
Frontend (Nginx)  
  │  
  ▼  
Backend (Flask REST API)  
  │  
  ▼  
PostgreSQL (StatefulSet + PVC)  
Redis (StatefulSet)

---

## 📦 Tech Stack

- **Frontend:** Nginx + HTML  
- **Backend:** Python (Flask REST API)  
- **Database:** PostgreSQL (StatefulSet with Persistent Volume)  
- **Cache:** Redis (StatefulSet)  
- **Platform:** OpenShift Local (CRC)  
- **Build System:** OpenShift BuildConfig (Binary Builds)

---

## 🔥 OpenShift Concepts Demonstrated

This project implements real-world OpenShift features:

- BuildConfig (binary builds)
- ImageStreams (internal registry)
- Deployments (frontend & backend workloads)
- StatefulSets (PostgreSQL & Redis)
- Services (internal service discovery)
- Routes (external HTTP access)
- Secrets (secure credential management)
- ConfigMaps (configuration injection)
- PersistentVolumeClaims (storage persistence)
- Horizontal Pod Autoscaler (HPA)

---

## 📁 Repository Structure

backend/              # Flask API service  
frontend/             # Nginx frontend  
openshift/  
├── 00-namespace.yaml  
├── app/              # Application deployments  
├── build/            # BuildConfigs + ImageStreams  
├── data/             # Stateful workloads (Postgres, Redis)  
├── infra/            # Services, Routes, ConfigMaps, Secrets, HPA  
scripts/  
└── deploy.sh         # Automated deployment script  
docs/  
└── architecture.md   # Architecture documentation + screenshots  

---

## ⚙️ Prerequisites

- OpenShift Local (CRC)
- `oc` CLI installed and configured
- Docker / Podman (optional for local testing)

---

## 🚀 Deployment Steps

```bash
# 1️⃣ Start OpenShift cluster
crc start

# 2️⃣ Login to cluster
oc login -u developer -p developer

# 3️⃣ Create project
oc new-project three-tier-app

# 4️⃣ Deploy full stack
./scripts/deploy.sh

# 5️⃣ Verify workloads
oc get pods

# 6️⃣ Verify storage
oc get pvc

# 7️⃣ Verify services
oc get svc

# 8️⃣ Access application
oc get route
---

🌐 Access Application
http://three-tier-route-three-tier-app.apps-crc.testing

---
📊 Key Highlights
Fully automated deployment using script
Stateful database with persistent storage
Secure secret management
OpenShift-native build pipeline
Scalable microservice architecture
Production-style YAML structure

---
🏁 Status

✔ Backend running
✔ Frontend running
✔ PostgreSQL running
✔ Redis running
✔ Route exposed
✔ PVC bound
✔ Fully functional OpenShift deployment

---


