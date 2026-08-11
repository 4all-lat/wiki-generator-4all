# Runbook [NNN]: [Title]

> **L1 Support Runbook**
> **Severity:** SEV1 | SEV2 | SEV3
> **Design Principle:** Copy-paste ready. Every command must be complete — no placeholders.

Last reviewed: YYYY-MM-DD

---

## Symptom

[What the operator sees. Be specific — alert name, log error, user complaint.]

- **Alert Name:** `[Alert name from monitoring system]`
- **Trigger Condition:** [e.g., CPU > 85% for 5 min]
- **Log Error Pattern:** [e.g., `ERROR: Connection refused to database`]
- **User Complaint:** [e.g., "Orders are not being created"]

---

## Immediate Action

> The first thing to do. Always a safe, reversible action.

[Single most important action — e.g., "Scale out the service to 5 replicas."]

```bash
[Exact command — no placeholders]
```

---

## Step-by-Step Procedure

### Step 1: [Action]

```bash
[Exact command]
```

**Expected output:**
```
[What the output should look like]
```

**If output is different:** [What to do if the output doesn't match]

### Step 2: [Action]

```bash
[Exact command]
```

**Expected output:**
```
[Expected output]
```

### Step 3: [Action]

```bash
[Exact command]
```

**Expected output:**
```
[Expected output]
```

### Step 4: [Action]

```bash
[Exact command]
```

**Expected output:**
```
[Expected output]
```

### Step 5: [Action]

```bash
[Exact command]
```

**Expected output:**
```
[Expected output]
```

---

## Verification

> How to confirm the issue is resolved.

```bash
[Verification command 1]
```

**Expected:** [What to see]

```bash
[Verification command 2]
```

**Expected:** [What to see]

- [ ] Health endpoint returns 200
- [ ] Error rate dropped to < 0.1%
- [ ] No new alerts for 10 minutes
- [ ] Users confirm the issue is resolved

---

## Escalation

> When and who to escalate to if steps fail.

| Condition | Escalate To | Method |
|-----------|-------------|--------|
| Steps do not resolve the issue | L2 On-call | PagerDuty: [link] |
| Issue recurs within 1 hour | L2 On-call | PagerDuty: [link] |
| Data loss is occurring | L2 + L3 | Phone: [+1-XXX-XXX-XXXX] |
| Runbook does not cover the symptom | L2 On-call | PagerDuty: [link] |

**SLA:** L2 must respond within [5 min for SEV1 / 15 min for SEV2 / 1 hour for SEV3].

---

## Post-Incident

> Mandatory follow-up after the incident is resolved.

- [ ] Create an incident report in [ticketing system]
- [ ] Update this runbook if steps were incomplete or incorrect
- [ ] Schedule a post-mortem within [48 hours]
- [ ] Identify root cause and create a prevention ticket
