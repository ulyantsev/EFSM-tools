# EFSM-tools

* [Introduction](#introduction)
* [Prerequisites](#prerequisites)
* [Building and running](#building-and-running)
* [Input data format for traces](#input-data-format-for-traces)
* [Input data format for LTL properties](#input-data-format-for-ltl-properties)
* [Mealy machine synthesis from traces and LTL properties based on incremental SAT solvers](#mealy-machine-synthesis-from-traces-and-ltl-properties-based-on-incremental-sat-solvers)
* [Mealy machine synthesis from traces and LTL properties based on SAT and QSAT solvers](#mealy-machine-synthesis-from-traces-and-ltl-properties-based-on-sat-and-qsat-solvers)
* [Plant model synthesis from traces and LTL properties](#plant-model-synthesis-from-traces-and-ltl-properties)
* [Plant model synthesis from behavior traces only](#plant-model-synthesis-from-behavior-traces-only)
* [Moore machine synthesis from traces and LTL properties](#moore-machine-synthesis-from-traces-and-ltl-properties)
* [Mealy machine synthesis from traces based on SAT and CSP solvers](#mealy-machine-synthesis-from-traces-based-on-sat-and-csp-solvers)
* [Publications and citing](#publications-and-citing)
* [Troubleshooting, questions, research collaboration, etc.](#troubleshooting-questions-research-collaboration-etc)

## Introduction

EFSM-tools is a toolset for finite-state machine (FSM) synthesis. It is mostly based on satisfiability solvers, and uses *traces* (aka IO-traces, *scenarios*) and LTL formulae as input. EFSM means "extended finite-state machine", an FSM with variables. However, within this toolset variables are Boolean and are often treated analogously to input events. The variant of the FSM synthesis problem being solved is *exact*: an FSM is generated with the given number of states, or its non-existence is reported.

The toolset implements the techniques described in the papers listed in [Publications and citing](#publications-and-citing).

EFSM-tools was developed in Computer Technologies Laboratory, ITMO University. Related projects by the same research group:

* [Toolset for deterministic finite automata (DFA) synthesis](https://github.com/ctlab/DFA-Inductor)
* MuACO toolset for EFSM synthesis based on ant colony optimization. Its Bitbucket repository is no longer available, but an archived copy exists in the Wayback Machine: [repository page](https://web.archive.org/web/20200712043302/https://bitbucket.org/chivilikhin_daniil/aco-for-automata), [source code archive](https://web.archive.org/web/20200712043302/https://bitbucket.org/chivilikhin_daniil/aco-for-automata/get/cdf9d926756e.zip) (about 79 MB)

## Prerequisites

To build the toolset, you need JDK 1.8 (or greater) and [ant](https://ant.apache.org/). The tool is intended to work on Linux and Windows. The most recent features are not tested on Windows, though. Running some examples may require bash.

EFSM-tools works with [cryptominisat](https://github.com/msoos/cryptominisat) and [lingeling](http://fmv.jku.at/lingeling/) SAT solvers, [Choco](http://choco-solver.org/) constraint (CSP) solver and [DepQBF](https://github.com/lonsing/depqbf) QSAT (QBF) solver. Choco is included into the toolset as a library. As for the rest, they must be installed separately. Make them available in command line as `cryptominisat4`, `lingeling` and `depqbf`.

Some of the tools which work with solvers require [limboole](http://fmv.jku.at/limboole/). Make it available in command line as `limboole`.

Different features of the toolset require different solvers, so probably there is no need to install all of them. More information is provided in other sections.

To view generated FSMs, you need [Graphviz](http://www.graphviz.org/) (on Linux, you may additionally install the XDot viewer).

## Building and running

To build the toolset, move to the root of the project and run:

```bash
ant
```

The JAR executables will be generated in the `jars` directory. Alternatively, download prebuilt JAR executables from the [releases page](https://github.com/ulyantsev/EFSM-tools/releases) (`efsm-tools-<version>-jars.zip`) and unpack the archive in the root of the project: it contains the `jars` directory. The prebuilt JARs require Java 8 or later. Then you can run a JAR tool like this and see the summary of its command line options:

```bash
java -jar jars/<tool-name>.jar
```

In addition, recent synthesis methods by default use the incremental version of cryptominisat4. The pre-built Linux binary is located in the [incremental-cryptominisat](/incremental-cryptominisat/) directory. Make the binary file `incremental-cryptominisat-binary` available in command line, e.g. (run from the root of the project):

```bash
sudo ln -s "$(pwd)/incremental-cryptominisat/incremental-cryptominisat-binary" /usr/local/bin/
```

To run `incremental-cryptominisat-binary`, you at least need to have cryptominisat4 installed. To rebuild it yourself, you need make, g++ and cryptominisat4. Run:

```bash
cd incremental-cryptominisat
make
```

If for some reason you are unable to use the incremental version of cryptominisat, the usual versions of cryptominisat and lingeling can be used instead (some jar tools have command line options to set the used solver).

## Input data format for traces

Behavior traces, or scenarios, are represented as text files. Each scenario is a pair of two consecutive lines: the first line represents inputs and the second one represents outputs. Trace elements are separated with semicolons. Trace files may have empty lines, which are ignored.

Inputs have the format `event[<Boolean formula over input variables>]`. The Boolean formula can be just `1` if there are no input variables. Nontrivial Boolean formulae can use Boolean operators `&` (and), `|` (or), `~` (not). Here are some examples of input declarations:

* `A[1]`
* `e1[x0 & ~x1]`

While each input is a combination of an event and, optionally, of variable values, each output is a combination of comma-separated actions, for example:

* `z0, z1, z4`
* `close, logout`

To see complete examples of trace files, you may examine the files [examples/elevator.sc](/examples/elevator.sc) and [examples/clock.sc](/examples/clock.sc).

More notes:

* For Mealy machine synthesis, the order of actions is important (i.e. outputs are compared as action strings), while for Moore machines it is not (i.e. outputs are compared as action sets).
* For Moore machine synthesis, the first input is always dummy (represented by the empty string). Thus, each input line starts with a semicolon.

## Input data format for LTL properties

LTL properties, or LTL formulae, are represented as text files. Each line represents a single LTL formula. Formulae may use temporal operators `X` (next), `F` (future), `G` (globally), `U` (until), `R` (release), Boolean operators `&&` (and), `||` (or), `!` (not), and atomic propositions `event(<event name or a comma-separated list of event names>)`, `action(<action name>)`, `variable(<variable name>)`.

To see complete examples of LTL property files, you may examine the files [examples/elevator.ltl](/examples/elevator.ltl) and [examples/clock.ltl](/examples/clock.ltl).

More notes:

* Empty lines are not permitted.
* There is a deprecated format which requires to write atomic propositions as `wasAction(co.<action name>)` and `wasEvent(ep.<event name>)`. Avoid this format.

## Mealy machine synthesis from traces and LTL properties based on incremental SAT solvers

This method is described as the "Iterative SAT-based" one in [[2]](#ref-sttt). It uses incremental cryptominisat by default, but switching to usual versions of cryptominisat or lingeling is possible using command line options. To run the tool:

```bash
java -jar jars/fast-automaton-generator.jar
```

Here are scripts to run several examples, including those from [[2]](#ref-sttt):

```bash
cd examples
ln -s ../c-lib .
./clock-fast.sh            # Alarm clock
./elevator-fast.sh         # Elevator
./cash-dispenser-fast.sh   # ATM
./editor-fast.sh           # Text editor
./jhotdraw-fast.sh         # JHotDraw
./cvs-fast.sh              # CVS client
./cas-protocol-fast.sh     # CAS protocol
./priority-queue-fast.sh   # Priority queue
./vending-machine-fast.sh  # Vending machine
```

## Mealy machine synthesis from traces and LTL properties based on SAT and QSAT solvers

Additional (but generally slower) methods for the same problem are described in [[2]](#ref-sttt). Run the following tool:

```bash
java -jar jars/qbf-automaton-generator.jar
```

It supports four methods of FSM synthesis based on:

* running a QSAT (QBF) solver (this method is quite slow)
* translating the QSAT instance to a SAT one and running a SAT solver (this method may require much memory)
* backtracking (no solver is used)
* iterative SAT-solving using a non-incremental solver (not described in the paper)

The concrete method can be selected using the `--strategy` command line option. FSM completeness requirement can be switched on by adding `--completenessType NORMAL`. The only supported QBF solver is DepQBF.

Here are scripts to run several examples, including those from [[2]](#ref-sttt):

```bash
cd examples
ln -s ../c-lib .
./clock.sh            # Alarm clock
./elevator.sh         # Elevator
./cash-dispenser.sh   # ATM
./editor.sh           # Text editor
./jhotdraw.sh         # JHotDraw
./cvs.sh              # CVS client
./cas-protocol.sh     # CAS protocol
./priority-queue.sh   # Priority queue
./vending-machine.sh  # Vending machine
```

## Plant model synthesis from traces and LTL properties

This is a spin-off of the FSM synthesis project which focuses on Moore machine synthesis for a specific application. In the industrial automation domain, controllers co-exist with plants. In formal modeling, it is natural to represent plants as nondeterministic Moore machines. Read more in [[3]](#ref-tii).

Run the tool:

```bash
java -jar jars/plant-automaton-generator.jar
```

Here are scripts to run some examples (the first one is from [[3]](#ref-tii)):

```bash
cd evaluation/plant-synthesis
ln -s ../../c-lib .
./cylinder.sh
./water-level.sh
```

## Plant model synthesis from behavior traces only

*1. Simplified version of the previous method.* If the input data does not have any LTL formulae, run `plant-automaton-generator.jar` with the option `--fast`. This will switch the solver-based algorithm to a much simpler and faster graph algorithm. The proper number of states will be determined automatically.

*2. Explicit-state method* [[4]](#ref-iecon). Enhanced explicit-state plant model construction with completion of trace-unsupported transitions based on input proximity:

```bash
java -jar jars/continuous-trace-builder.jar --type explicit-state --config <config file> --dataset <dataset file>
```

Configuration files describe inputs and outputs of the plant model. A dataset file must be precompiled from traces represented in the format of the Apros continuous process simulator. Examples of configuration, a script to generate traces and a script to precompile a dataset can be found in [evaluation/counter](/evaluation/counter).

*3. Constraint-based (symbolic) method* [[4]](#ref-iecon). Synthesizes purely symbolic models which are easier for the verifier [NuSMV](http://nusmv.fbk.eu/) to process. Run:

```bash
java -jar jars/continuous-trace-builder.jar --type constraint-based --config <config file> --dataset <dataset file> --constraintBasedDisableOIO_CONSTRAINTS --constraintBasedDisableMONOTONIC_FAIRNESS_CONSTRAINTS --constraintBasedDisableCOMPLEX_FAIRNESS_CONSTRAINTS
```

*4. Modular method* [[5]](#ref-etfa). Modular explicit-state plant model construction. An example is given in [evaluation/counter/modular.sh](/evaluation/counter/modular.sh).

## Moore machine synthesis from traces and LTL properties

The tool `jars/plant-automaton-generator.jar` can also be used to generate usual deterministic Moore machines. Add `--deterministic` (and, optionally, `--bfsConstraints`) to command line options. Note that in this case all traces have to start with the same tuple of outputs.

Here are scripts to run some examples:

```bash
cd evaluation/moore-machine-synthesis
ln -s ../../c-lib .
./cylinder.sh
./water-level.sh
```

## Mealy machine synthesis from traces based on SAT and CSP solvers

This set of tools is partially described in [[1]](#ref-icmla).

FSM identification using the Choco CSP solver:

```bash
java -jar jars/builder.jar
```

FSM identification using the cryptominisat SAT solver (must be available under the name `cryptominisat4`):

```bash
java -jar jars/sat-builder.jar
```

Auxiliary tools (for experiments, etc.), also generated in the `jars` directory:

* `automaton-generator.jar`: generate a random EFSM with the given parameters
* `scenarios-generator.jar`: generate scenarios for the given EFSM
* `isomorphism-checker.jar`: check two EFSMs for isomorphism
* `completeness-checker.jar`: check an EFSM for completeness (completeness here means rather coverage of transitions by traces)
* `consistency-checker.jar`: check EFSM compliance with a set of scenarios

## Publications and citing

1. <a id="ref-icmla"></a>Ulyantsev V., Tsarev F. Extended finite-state machine induction using SAT-solver. *10th International Conference on Machine Learning and Applications (ICMLA)*, vol. 2, pp. 346–349. IEEE, 2011. DOI: [10.1109/ICMLA.2011.166](https://doi.org/10.1109/ICMLA.2011.166)
2. <a id="ref-sttt"></a>Ulyantsev V., Buzhinsky I., Shalyto A. Exact finite-state machine identification from scenarios and temporal properties. *International Journal on Software Tools for Technology Transfer*, 20(1), pp. 35–55, 2018. DOI: [10.1007/s10009-016-0442-1](https://doi.org/10.1007/s10009-016-0442-1). Preprint: [arXiv:1601.06945](https://arxiv.org/abs/1601.06945)
3. <a id="ref-tii"></a>Buzhinsky I., Vyatkin V. Automatic inference of finite-state plant models from traces and temporal properties. *IEEE Transactions on Industrial Informatics*, 13(4), pp. 1521–1530, 2017. DOI: [10.1109/TII.2017.2670146](https://doi.org/10.1109/TII.2017.2670146). Accepted version: [Aalto repository](https://acris.aalto.fi/ws/portalfiles/portal/33889150/ELEC_Buzhinsky_etal_Automatic_Inference_of_Finite_IEEETraIndInf_13_1521_accepted.pdf)
4. <a id="ref-iecon"></a>Buzhinsky I., Pakonen A., Vyatkin V. Scalable methods of discrete plant model generation for closed-loop model checking. *43rd Annual Conference of the IEEE Industrial Electronics Society (IECON)*, pp. 5483–5488. IEEE, 2017. DOI: [10.1109/IECON.2017.8216949](https://doi.org/10.1109/IECON.2017.8216949). Accepted version: [Aalto repository](https://acris.aalto.fi/ws/portalfiles/portal/33889716/ELEC_Buzhinsky_etal_Scalable_Methods_of_Discrete_IECON_2017_accepted.pdf)
5. <a id="ref-etfa"></a>Buzhinsky I., Vyatkin V. Modular plant model synthesis from behavior traces and temporal properties. *22nd IEEE International Conference on Emerging Technologies and Factory Automation (ETFA)*, pp. 1–7. IEEE, 2017. DOI: [10.1109/ETFA.2017.8247578](https://doi.org/10.1109/ETFA.2017.8247578). Accepted version: [Aalto repository](https://acris.aalto.fi/ws/portalfiles/portal/33889897/ELEC_Buzhinsky_etal_Modular_Plant_Model_Synthesis_ETFA_2019.pdf)

If you use EFSM-tools in your research, please cite [[2]](#ref-sttt), or the paper describing the specific method you used. Citation metadata is also available in [CITATION.cff](CITATION.cff) (see "Cite this repository" on GitHub).

## Troubleshooting, questions, research collaboration, etc.

For issues with the tool, bugs, etc., please open a [GitHub issue](https://github.com/ulyantsev/EFSM-tools/issues).

Regarding research collaboration, email Vladimir Ulyantsev (vl.ulyantsev@gmail.com) and Igor Buzhinsky (igor.buzhinsky@gmail.com).
