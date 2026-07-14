# fusion-tagging-repro

A minimal reproducible example for investigating how published outputs are
tagged on Seqera Compute when Fusion is the filesystem layer.

## Background

On a Fusion-enabled Seqera Compute compute environment, files written to S3 are
tagged by Fusion according to the `FUSION_TAGS` pattern that Nextflow passes in.
The default pattern tags everything in the work directory as
`nextflow.io/temporary=true`, and the Seqera Compute retention policy adds an S3
lifecycle rule that expires objects carrying that tag. A customer reported that
published outputs (e.g. `multiqc_report.html`) were disappearing, which points to
published objects also receiving the `temporary` tag.

This repo publishes two kinds of output so their S3 object tags can be inspected
directly:

- **A single file** — `multiqc_report.html` (from process `MAKE_FILE`)
- **A directory** — `fastqc/` with a few files (from process `MAKE_DIR`)

## Two branches

| Branch            | Publish mechanism                                   |
|-------------------|-----------------------------------------------------|
| `main`            | Classic `publishDir` process directive              |
| `workflow-output` | Second-generation workflow `output {}` definition   |

Both branches take an `--outdir` parameter and produce the same published
layout, so the resulting S3 object tags can be compared side by side.

## Running on Seqera Compute

```bash
# Classic publishDir
nextflow run robsyme/fusion-tagging-repro \
    -r main \
    --outdir s3://scidev-playground-us-east-1/robsyme/fusion-tagging-repro/publishdir

# Workflow output syntax
nextflow run robsyme/fusion-tagging-repro \
    -r workflow-output \
    --outdir s3://scidev-playground-us-east-1/robsyme/fusion-tagging-repro/workflow-output
```

## Inspecting the tags

After a run completes, check the tags on the published objects:

```bash
aws s3api get-object-tagging \
    --bucket scidev-playground-us-east-1 \
    --key robsyme/fusion-tagging-repro/publishdir/multiqc_report.html \
    --query TagSet --output json
```

A published object that comes back tagged `nextflow.io/temporary=true` would be
subject to the retention lifecycle rule.
