# 🏗️ Architecture Deep Dive

## Overview

This project follows a **three-tier architecture** deployed on OpenShift:

- Presentation Layer → Frontend (Nginx)
- Application Layer → Backend (Flask API)
- Data Layer → PostgreSQL + Redis

---

## 🔄 Request Flow

1. User sends request via browser
2. OpenShift Route exposes the application externally
3. Request goes to Frontend (Nginx)
4. Frontend communicates with Backend API
5. Backend interacts with:
   - PostgreSQL (persistent storage)
   - Redis (caching layer)

---

## 🧠 Design Decisions

### Why StatefulSet for DB?
- Stable network identity
- Persistent storage (PVC)
- Required for databases

### Why BuildConfig?
- Native OpenShift CI/CD
- No need for external pipeline (for lab/demo)

### Why Route instead of Ingress?
- OpenShift-native external exposure
- Built-in TLS termination

---

## 📈 Scaling Strategy

- HPA scales frontend/backend based on CPU
- Database remains stateful (manual scaling)

---

## 🔐 Security Considerations

- Secrets for DB & Redis passwords
- SCC constraints (anyuid for PostgreSQL)
- Internal service communication only

---

## ⚠️ Limitations (Lab Environment)

- HPA metrics may not work in CRC
- No TLS certificates configured
- No production-grade monitoring

---

## 🚀 Future Enhancements

- GitOps (ArgoCD)
- Helm Chart templating
- Observability (Prometheus + Grafana)
- CI/CD pipeline (GitHub Actions)
