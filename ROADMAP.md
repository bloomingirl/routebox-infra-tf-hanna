# Roadmap

This document tracks the planned evolution of the RouteBox infrastructure and its supporting services.

## Sprint 2 - Infrastructure Foundations (Current)
- [x] Network module (VPC, subnets, routing, security groups)
- [x] Development environment wiring
- [ ] Compute module (ECS, ALB)
- [ ] Database module (RDS PostgreSQL)
- [ ] Remote state backend (S3 + DynamoDB)
- [ ] GitHub Actions CI/CD pipeline

## Sprint 3 - Shipments API
- [ ] Core shipment lifecycle service
- [ ] Integration with the infrastructure compute module

## Sprint 4 - Tracking Events
- [ ] Real-time event ingestion and streaming

## Sprint 5 - Route Optimizer
- [ ] ML-driven route optimization service

## Sprint 6 - Operations Console
- [ ] Admin dashboards and operational oversight

## Longer Term
- Multi-region deployment
- GitOps-based promotion across dev, staging, and prod
- Observability and alerting (CloudWatch dashboards, alarms)

This roadmap reflects production-inspired infrastructure practices and platform engineering patterns, and will evolve as each service comes online.
