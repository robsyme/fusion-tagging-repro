#!/usr/bin/env nextflow

/*
 * Minimal reproducible example (second-generation workflow output syntax).
 *
 * Same two processes as the `main` branch, but published via the workflow
 * `publish:` section and top-level `output {}` block instead of publishDir:
 *   - MAKE_FILE publishes a single file (multiqc_report.html)
 *   - MAKE_DIR  publishes a directory (fastqc/ with a few files)
 *
 * The publish location is the outputDir, driven by params.outdir (see
 * nextflow.config). When run on a Fusion-enabled Seqera Compute CE, inspect
 * the published objects' S3 tags to see whether they are tagged
 * nextflow.io/temporary=true.
 */

process MAKE_FILE {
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
    main:
    MAKE_FILE()
    MAKE_DIR()

    publish:
    file_report = MAKE_FILE.out
    dir_report  = MAKE_DIR.out
}

output {
    file_report {
        path '.'
        tags purpose: 'published-output'
    }
    dir_report {
        path '.'
        tags purpose: 'published-output'
    }
}
