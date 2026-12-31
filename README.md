# A masked return in the self-compilation of Sounio

[Read the preprint (PDF)](Sounio-masked-return-v0.2.1.pdf) · [Typst source](preprint.typ) · [Evidence and replay materials](https://doi.org/10.5281/zenodo.25806934)

**Demetrios C. Agourakis** · [ORCID](https://orcid.org/0009-0001-8671-8878) · Version 0.2.1

During one self-compilation of a frozen Sounio compiler, changing the return value of `compile_expr` affected all 6,982 observed returns. The trace first diverged at event 3. All 29 direct call sites overwrite the return register immediately, and both builds emitted identical 97,576-byte executables. The paper examines what the trace reveals about this execution and the limits of that evidence.

## Read and verify

Run `sha256sum -c SHA256SUMS` to verify the PDF in this checkout. To render a separate copy with Typst 0.15.2, run `typst compile preprint.typ rebuilt.pdf`. The manuscript uses Libertinus Serif and Lato.

## Citation and data

Agourakis, D. C. (2026). *A masked return in the self-compilation of Sounio* (Version 0.2.1) [Preprint]. Zenodo. [10.5281/zenodo.25809582](https://doi.org/10.5281/zenodo.25809582)

The v0.2.1 PDF displays the concept DOI on page one. The [v0.2 release](https://github.com/Sounio-lang/masked-return-preprint/releases/tag/v0.2) preserves the original PDF ([v0.2 DOI](https://doi.org/10.5281/zenodo.25809583)).

For the traces and replay materials, cite the [evidence dataset](https://github.com/Sounio-lang/masked-return-evidence) separately. Its v0.2 DOI is [10.5281/zenodo.25806934](https://doi.org/10.5281/zenodo.25806934).

[CITATION.cff](CITATION.cff) provides the preferred citation. The concept DOI for all preprint versions is [10.5281/zenodo.25809582](https://doi.org/10.5281/zenodo.25809582).
