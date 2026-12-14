---
paths:
  - "**/cdk.json"
  - "**/*stack*.py"
  - "**/*stack*.ts"
  - "**/*construct*.py"
  - "**/*construct*.ts"
  - "**/cdk/**/*.py"
  - "**/cdk/**/*.ts"
  - "**/infra/**/*.py"
  - "**/infra/**/*.ts"
---
# AWS CDK v2 (aws-cdk-lib 2.60 to 2.277 pinned across repos; 2.x API)

- Don't change the id of a stateful construct (bucket, table, database, KMS key) or move it under a new
  parent. A new logical ID makes CloudFormation replace the resource.
- Don't nest stateful resources inside constructs that get refactored or renamed. Put them in their own
  stack and turn on termination protection there.
- Add a unit test that asserts the logical IDs of stateful resources stay fixed.
- Call `overrideLogicalId` (Python `override_logical_id`) to keep an old logical ID after a refactor.
- Set `removal_policy` explicitly on every stateful resource. RETAIN orphans the resource instead of
  deleting it; DESTROY deletes it when it leaves the stack, so use it only for disposable data.
- Use SNAPSHOT for databases and volumes that support it: the resource is deleted after a snapshot.
- Don't rename, remove or change a value another stack imports. The export is locked and blocks the
  producer's update.
- To detach a consumer: remove the reference first, keep `stack.export_value(...)` until consumers are
  gone, then remove the producer resource.
- Pass construct objects between stacks in the same app. Use `Fn.import_value` or `from_*` lookups only
  across separate apps.
- Don't flip `@aws-cdk/core:stackRelativeExports` in cdk.json without a plan: it changes export names.
- Commit `cdk.context.json` after any `from_lookup` call. It pins looked-up values so re-synth gives the
  same template.
- Don't read live AWS state at synth for values that can change (latest AMI, latest SSM value). A later
  change replaces resources.
- Keep config in props. Read environment variables only at the app entry point, never inside constructs.
- Model each stage as its own stack with its config in code, not in deploy-time parameters.
- Don't make AWS write calls during synth. Synth must have no side effects.
- Don't hard-code physical names (`bucket_name`, `table_name`). Let CDK generate them so replacement and
  a second deploy both work.
- Set cdk.json feature flags explicitly. A project without a flag keeps old behaviour after an upgrade.
- Run `cdk diff` before every deploy and read every Replacement line.
- Don't use `if`, `len`, slicing or string comparison on token values such as `bucket_name`, `arn` or
  `vpc_id`. They resolve only at deploy time.
- Pass list tokens straight into constructs. Never index or concatenate them. Concatenated string tokens
  are still tokens, so don't parse or compare them.
- Make structural decisions in Python or TypeScript, not with CloudFormation Conditions or `Fn::If`.
- Use the resource's `grant_*` / `grant*` methods instead of hand-written policies. They scope permissions
  minimally.
- Don't write policy statements with `resources=["*"]`. Scope them to the specific ARN.
- Enforce org guardrails with SCPs and permission boundaries; a wrapper construct is not enough alone.
- Use an Aspect to check removal policy and log retention across a stack.
- Reference secrets by name or ARN (`Secret.from_secret_name_v2`, SSM). Never put secret values in code,
  templates or env vars.
- Lambda env vars are capped at 4 KB in total and are literal strings. Keep secrets out of them.
- Don't use deprecated Lambda runtimes. As of 2026-12, python3.8, 3.9 and 3.10, and nodejs16.x, 18.x and
  20.x are deprecated (no security patches). Check the runtime support page for the current list.
- A deprecated runtime still updates until its block-update date, but rollback to it is blocked after
  that. Migrate before then.
- Prefer Amazon Linux 2023 runtimes (python3.12 or later, nodejs22.x or later). Amazon Linux 2 reached end
  of life on 2026-06-30.
- Don't pass `log_retention` to `lambda_.Function`; it is deprecated. Create a `logs.LogGroup` with
  retention and pass it as `log_group`.
- Trap: switching from `log_retention` to a LogGroup renames the log group, so anything that references
  the name as a string breaks.
- Always set log retention explicitly. CDK keeps logs forever by default.
- Split a stack before it nears 500 resources. The template body is capped at 51,200 bytes inline and
  1 MB via S3.
- Don't change CDK-managed resources in the console. Out-of-band changes cause drift and failed deploys.

Sources: docs.aws.amazon.com/cdk/v2/guide (best-practices, tokens, featureflags);
docs.aws.amazon.com/lambda/latest/dg (lambda-runtimes, runtime-support-policy, configuration-envvars);
docs.aws.amazon.com/AWSCloudFormation/latest/UserGuide/cloudformation-limits; installed aws-cdk-lib 2.210.0 source
