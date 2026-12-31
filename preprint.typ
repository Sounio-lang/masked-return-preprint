#set document(author: "Demetrios C. Agourakis", title: "A masked return in the self-compilation of Sounio", keywords: ("self-hosting", "compiler testing", "execution traces", "mutation testing"))
#set page(paper: "a4", margin: (x: 24mm, top: 22mm, bottom: 23mm), numbering: "1")
#set text(font: "Libertinus Serif", size: 11pt, lang: "en")
#set par(justify: true, leading: .63em)
#show heading: set text(font: "Lato", fill: rgb("#193c49"))
#set heading(numbering: "1.")
#show raw: set text(size: .87em)
#let note(body)=block(inset: (x:10pt,y:8pt),fill:rgb("#f0f5f5"),width:100%,body)
#text(font:"Lato",size:10pt)[Systems research preprint · Version 0.2.1 · 31 December 2026#h(1fr)#link("https://doi.org/10.5281/zenodo.25809582")[Concept DOI 10.5281/zenodo.25809582]]
#v(6pt)
#text(font:"Lato",size:27pt,weight:"bold",fill:rgb("#193c49"))[A masked return in the\ self-compilation of Sounio]
#v(5pt)
#text(size:14pt)[An execution-level audit of a frozen compiler binary]
#v(4pt)
#text(size:12pt,weight:"bold")[Demetrios C. Agourakis]
#linebreak()
#text(size:10pt)[Biomaterials and Regenerative Medicine Post-Graduate Program,\
Pontifícia Universidade Católica de São Paulo (PUC-SP), Sorocaba, SP, Brazil]
#linebreak()
#text(size:9pt)[ORCID #link("https://orcid.org/0009-0001-8671-8878")[0009-0001-8671-8878] · #link("mailto:demetrios@agourakis.med.br")[demetrios\@agourakis.med.br]]
#v(8pt)

*Abstract.* During self-compilation of a frozen Sounio compiler, a routine-return trace distinguished two builds that emitted identical executables. We changed one byte in a separate AMD64 compiler copy so that `compile_expr` returned one in place of zero. The first observed difference was event 3: the recursive call compiling the index in `buf[off as usize]` returned to the closing bracket. Across 6,982 calls, every return status changed. In paired executions from source-reference states, all five caller-visible buffers agreed byte for byte at every return. All 29 direct call sites in the frozen binary immediately overwrite the return register. This accounts for the masking observed in the native runs: both compilers emitted the same 97,576-byte executable. The artifact contains the seed binary, build receipt, call-site disassembly, native traces and checks for replaying this positive control.

= Question and experimental unit

What additional evidence can a trace provide when two self-compilation outputs compare equal? In this experiment the *input compiler* is a program called `alternate.elf`, built from `boot3.sio` by the Sounio stage0 compiler. Its *output* is a new executable produced by giving that program `boot3.sio` as input. The mutation changes the input compiler. Its effect on the output is the question under test. The source and original input compiler remain fixed throughout.

The routine under observation, `compile_expr`, parses an expression and emits machine code. Parsing an index or a right operand can enter the routine again before the outer call returns. The frozen source ends this routine by writing the emission position and token cursor back to the state array, clearing the precedence slot and returning zero. These distinct ways of conveying results make the routine a useful site for a positive control.

We predicted that a change confined to the return status would be visible at the first return and would leave the child executable identical. The artifact includes the experimenters’ prediction note. Its timing is documented by the experimenters; the note has no independently authenticated timestamp. The earlier baseline trace informed the choice of routine and the predicted event number. The experimental unit is one frozen self-compilation workload with one deliberately selected mutation.

#pagebreak()
= Method

*Native execution.* We ran the original compiler and its modified copy from their normal process entry points, first directly and then under an observer. Both received the same source bytes. The intervention changes the low immediate byte of the final `movabs rax, 0` to produce `movabs rax, 1`. The replay checks the original instruction and its epilogue and verifies that exactly one byte differs between the input compilers. It compares the emitted ELF files with `cmp`. SHA-256 digests identify the files used in this comparison.

The observer uses Linux `ptrace` breakpoints in the child process at entry to `compile_expr` and immediately before its final `leave; ret`. An entry records the token cursor, emission position and minimum precedence. A return records the cursor, emission position and scalar result. Event numbers start at one. A stack of invocation identifiers matches each return to its entry, including nested calls. The direct executions supply a control for the observer's effect on the emitted artifact.

*Reference and paired execution.* A separate lowering translates the restricted constructs used in the frozen Sounio source to C++. Fixed-size arrays become C++ arrays passed by reference; a small runtime supplies host operations. The replay regenerates this code and verifies the instrumented translation used in the comparison. The C++ compiler builds it with wrapping signed arithmetic. The lowerer and runtime are executable specifications with their own assumptions; their agreement with the native routine is an empirical result.

At each reference invocation the harness snapshots all five incoming buffers, calls the AMD64 routine on those buffers, captures their contents at return, restores the input bytes at the same addresses, and executes the reference body. Recursive reference calls undergo the same procedure. The scalar return and cursor are recorded separately. For each buffer, the harness compares its entire final contents, including bytes beyond the emission cursor.

#table(columns:(1fr,1fr,1fr,1fr,1fr),align:center,stroke:.45pt, inset:5pt,
 [`code`],[`st`],[`src`],[`td`],[`sb`],
 [262,144 B],[262,144 B],[1,048,576 B],[2,097,152 B],[8,192 B])
#text(size:9.5pt)[Table 1. Caller-visible memory compared per return: 3,678,208 bytes. The cursor is also available as a word in `st`.]

*Controls.* In the baseline comparison, the original native routine and the reference agreed in scalar result, cursor and buffers for all 6,982 calls. The standalone native event sequence also matched the reference sequence. For the intervention we repeated the paired comparison with the modified routine, tracking buffer equality separately from the deliberately changed return. The paired harness continues its reference execution using the reference result. The modified compiler's autonomous behavior is measured by the separate native executions.

#pagebreak()
= Results

In `rd`, line 30 of the frozen source reads `let v = buf[off as usize]`. Call 1 starts at token 23 (`buf`) with emission position 164. The primary parser sees the opening bracket and invokes `compile_expr` on the index at token 25 (`off`), now at position 172. At event 3 this nested call has consumed `off as usize` and returns with the cursor at token 28 (`]`) and emission position 179. The two scalar results are the first difference in the recorded fields. Call 1 subsequently consumes the bracket and returns at token 29.

#table(columns:(auto,1.2fr,auto,auto,1fr,1fr),align:(x,y)=>if x==1 {left} else {center},stroke:.45pt,inset:5pt,
 [Event],[Boundary],[Cursor],[Emission\ position],[Original /\ reference],[Modified],
 [1],[Enter call 1],[23],[164],[min. prec. 0],[min. prec. 0],
 [2],[Enter call 2],[25],[172],[min. prec. 0],[min. prec. 0],
 [*3*],[*Exit call 2*],[*28*],[*179*],[*return 0*],[*return 1*],
 [4],[Exit call 1],[29],[185],[return 0],[return 1])
#text(size:9.5pt)[Table 2. First four recorded boundaries in order. Cursor and emission position are identical across runs. Event 3 is the first difference at the resolution of this observer.]

Both traces contained 13,964 events. All 6,982 entry tuples matched. Each of the 6,982 return tuples differed only in its scalar result. At every corresponding paired return, the five native buffers matched the reference buffers. Every direct and observed native run exited successfully. All four emitted executables compared equal byte for byte, as did the executable generated by the paired harness. Their length was 97,576 bytes.

*Why the difference was masked.* After a recursive call the frozen caller reloads its working variables from the state array. One call site reads, in the original notation:
#block(inset:8pt,fill:rgb("#f0f5f5"))[`compile_expr(code, st, src, td, sb); cp = st[0]; t = st[1]`]
The binary supplies a direct check. In the 76 functions named by the stage0 map, disassembly identifies 29 direct calls to `compile_expr` at `0x41bb2e`. At all 29 sites the next instruction is `mov rax, QWORD PTR [rbp-0x10]`: it overwrites the scalar result with the state pointer. At the index-parsing site (source line 919), the call is at `0x41b2ff` and the overwrite at `0x41b304`. The source also has 29 call sites that reload the emission position and cursor from state. The trace locates the changed observation; these instructions explain how execution continued with the same cursor and emission position.

= Interpretation

The result establishes a differential property for the observed trajectory. The two compilers made the same sequence of recorded calls and emitted identical output despite a reproducible disagreement at every recorded return. The paired comparisons also give a byte-level account of five buffers at those boundaries. The observations leave open instruction order, transient writes, other registers, other inputs and equivalence of the two implementations on arbitrary states. A return-status change chosen at a site where callers discard that value says little about how often a naturally occurring defect would survive a build.

#pagebreak()
= Relation to earlier work

Diverse double-compiling relates a candidate executable to its claimed source under assumptions about a trusted compiling path and its environment. Wheeler gives the correspondence argument and applies it to real compilers #link("https://dwheeler.com/trusting-trust/dissertation/")[[1]]. Here the intervened object is the *compiler performing the build*; the compared objects are its *outputs*. Equal outputs in these two runs therefore do not constitute a false acceptance of the modified compiler by DDC.

Translation validation asks whether a particular translation implements its source semantics #link("https://weizmann.elsevierpure.com/en/publications/translation-validation-2/")[[2]]. Our comparisons cover the dynamic calls reached by one self-input. A shared mistake in the reference and native code could remain invisible. Howden’s weak mutation testing provides the closest conceptual precedent: a changed component can produce an observable internal difference even when the final output agrees #link("https://doi.org/10.1109/TSE.1982.235571")[[4]]. Mutation testing distinguishes reaching a changed operation, changing internal state, and propagating the change to an observable output #link("https://cs.gmu.edu/~offutt/softwaretest/preface-public.pdf")[[3]]. The present contribution is a reproducible instance of that distinction in a compiler bootstrap, with a named return event and the output bytes available for inspection.

= Reproduction and scope

Extract the Zenodo ZIP [5], then unpack `sounio-trace-evidence-v0.2.tar.gz`. On Linux AMD64, run #box[`bash check-replay.sh`] from the extracted directory. The evidence archive is pinned by SHA-256 below. The replay starts with the archived static executable `c-seed-static` (seed digest in `provenance/seed.sha256`). It compiles the frozen 71,811-byte `boot3.sio` and compares both the build log and the 158,571-byte first-generation ELF with the archived originals. The seed’s own construction remains a trust assumption.

The replay also rechecks the 29 call sites with GNU objdump, regenerates the C++ reference, and repeats the native and paired comparisons. It requires Bash, Python 3, a C compiler, GNU C++ with C++20 support, standard shell utilities, permission to trace a child process, a sufficiently high stack limit and availability of the fixed mapping address. Inspect event 3 in `evidence/alternate.events` and `evidence/return-one.events`, and call 2 in `evidence/calls.tsv`. The disassembly rows are in `evidence/direct-calls.tsv`.

#text(size:8pt)[Evidence archive SHA-256: `bc1d901b3274d04e127cd9ea068b83491e562b9012081b63525ef7bb9e38e6d3`]

The archived traces and paired results were reproduced from a fresh extraction on the same host. Independent replication on another host would test portability of the harness. Measuring sensitivity to other mutation sites would require a sampling rule and an explicit detection criterion. The 6,982 calls are coverage of this workload, not independent fault trials. Physical fault rates, DDC false-acceptance probabilities and universal source--binary equivalence remain outside the evidence provided by this execution.

#heading(numbering:none)[References]
#text(size:10pt)[
1. D. A. Wheeler. _Fully Countering Trusting Trust through Diverse Double-Compiling._ PhD dissertation, George Mason University, 2009. #link("https://dwheeler.com/trusting-trust/dissertation/")[Dissertation and supporting artifacts.]
2. A. Pnueli, M. Siegel and E. Singerman. “Translation Validation.” TACAS, 1998. #link("https://weizmann.elsevierpure.com/en/publications/translation-validation-2/")[Publication record.]
3. P. Ammann and J. Offutt. _Introduction to Software Testing_, 2nd ed. Cambridge University Press. #link("https://cs.gmu.edu/~offutt/softwaretest/preface-public.pdf")[Authors’ preface on fault propagation and observation.]
4. W. E. Howden. “Weak Mutation Testing and Completeness of Test Sets.” _IEEE Transactions on Software Engineering_, SE-8(4), 371–379, 1982. #link("https://doi.org/10.1109/TSE.1982.235571")[DOI.]
5. D. C. Agourakis. _Evidence for A masked return in the self-compilation of Sounio._ Version 0.2. Dataset. Zenodo. #link("https://doi.org/10.5281/zenodo.25806934")[https://doi.org/10.5281/zenodo.25806934]
]
