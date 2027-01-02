# Infrastructure and recovery

Signal Echo plans to use portable Kubernetes deployment contracts and Terraform-managed infrastructure. DigitalOcean is the first provider under evaluation. PostgreSQL is the proposed first application datastore. Follow the [Terraformer repository](https://github.com/Signal-Echo-Security/signalecho-terraformer) for current roots, provider decisions, state, and review and apply procedures.

## Restore exercise

Coordinate the exercise with [Storm Harbor](https://github.com/Storm-Harbor/storm-harbor-control-plane). Signal Echo supplies the workload, synthetic fixtures, and product acceptance checks. Design the backup and credential access so the restore can proceed in a separate provider failure domain.

1. Take a portable encrypted backup of the synthetic dataset and record the source time and baseline for the exercise.
2. Restore the application and database in a second cloud. Verify the recovered public URL and retrieve a previously confirmed synthetic report.
3. Repeat a synthetic submission to verify idempotency and inspect availability and readiness.
4. Compare the recovered state to the baseline. Record the observed recovery time, data loss, and result of each check in the owning issue. Share operational evidence with Storm Harbor and Harbor Lens using records that exclude incident content.

The [Signal Echo specification](https://github.com/Signal-Echo-Security/hub-signalecho/blob/develop/SPECS-FULL-SIGNAL-ECHO.md#6-infrastructure-reliability-and-android-release) defines the infrastructure and Android release gates.
