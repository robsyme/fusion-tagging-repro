#!/usr/bin/env nextflow

/*
 * Minimal reproducible example (classic publishDir).
 *
 * Two processes publish outputs that mirror the files a customer reported
 * vanishing on Seqera Compute:
 *   - MAKE_FILE publishes a single file (multiqc_report.html)
 *   - MAKE_DIR  publishes a directory (fastqc/ with a few files)
 *
 * When run on a Fusion-enabled Seqera Compute CE, inspect the published
 * objects' S3 tags to see whether they are tagged nextflow.io/temporary=true.
 */

process MAKE_FILE {
    publishDir params.outdir, mode: 'copy', tags: [purpose: 'published-output']

    output:
    path 'multiqc_report.html'

    script:
    """
    cat > multiqc_report.html <<'HTML'
    <html><body><h1>MultiQC repro report</h1></body></html>
    HTML
    """
}

process MAKE_DIR {
    publishDir params.outdir, mode: 'copy', tags: [purpose: 'published-output']

    output:
    path 'fastqc'

    script:
    """
    mkdir -p fastqc/nested
    printf '<html>fastqc sample1</html>\\n' > fastqc/sample1_fastqc.html
    printf '<html>fastqc sample2</html>\\n' > fastqc/sample2_fastqc.html
    printf 'nested detail\\n'               > fastqc/nested/details.txt
    """
}

workflow {
    MAKE_FILE()
    MAKE_DIR()
}
