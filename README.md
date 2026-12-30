# A masked return in the self-compilation of Sounio

[Read the preprint (PDF)](Sounio-masked-return-v0.2.pdf) · [Typst source](preprint.typ) · [Evidence and replay materials](https://doi.org/10.5281/zenodo.25806934)

**Demetrios C. Agourakis** · [ORCID](https://orcid.org/0009-0001-8671-8878) · Version 0.2

During one self-compilation of a frozen Sounio compiler, changing the return value of `compile_expr` affected all 6,982 observed returns. The trace first diverged at event 3. All 29 direct call sites overwrite the return register immediately, and both builds emitted identical 97,576-byte executables. The paper examines what the trace reveals about this execution and the limits of that evidence.

## Read and verify

Run `sha256sum -c SHA256SUMS` to verify the archived PDF. To render a separate copy with Typst 0.15.2, run `typst compile preprint.typ rebuilt.pdf`. The manuscript uses Libertinus Serif and Lato.

## Citation and data

[CITATION.cff](CITATION.cff) describes the manuscript. The [Zenodo metadata](.zenodo.json) links the preprint to its supplementary dataset using `isSupplementedBy`. The dataset has its own DOI, [10.5281/zenodo.25806934](https://doi.org/10.5281/zenodo.25806934). Its [repository](https://github.com/Sounio-lang/masked-return-evidence) contains instructions for replaying the experiment.
