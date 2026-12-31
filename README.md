# ReducedComplexityModeling

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://JuliaRCM.github.io/ReducedComplexityModeling.jl/stable)
[![Latest](https://img.shields.io/badge/docs-latest-blue.svg)](https://JuliaRCM.github.io/ReducedComplexityModeling.jl/latest)
[![Build Status](https://github.com/JuliaRCM/ReducedComplexityModeling.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/JuliaRCM/ReducedComplexityModeling.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/JuliaRCM/ReducedComplexityModeling.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/JuliaRCM/ReducedComplexityModeling.jl)

`ReducedComplexityModeling.jl` provides snapshot and structured training data containers,
reduced-basis models, parameter spaces and samplers with HDF5 persistence, parameter-fitting
problems, and neural-network data loaders for reduced-order modeling of geometric integrator
solutions. It builds on `GeometricBase`, `GeometricEquations`, `GeometricSolutions`, `Optim`,
`ForwardDiff`, and `AbstractNeuralNetworks` to connect numerical integration data with
reduced-basis and machine-learning workflows.

## Key Features

- **Snapshot and structured training data**: `GeometricIntegratorData`,
  `GeometricIntegratorEnsembleData` (with `Dependent` and `Independent` snapshot layouts), and
  `TrainingData{SpaceType, DataType, SystemType}` combining `ObservableSpace` or `IntrinsicSpace`
  with `GeometricBase` data and system types.
- **Reduced-basis modeling**: `ReducedBasisModel`, `POD`, `reduce!`, `compose`, and `project` for
  computing reduced bases from snapshot matrices, forming reduced `ODEProblem` instances, and
  projecting reduced `GeometricSolution` trajectories back to the full state space, together with
  unexported symplectic basis schemes `CotangentLiftSVD`, `CotangentLiftEVD`, and `ComplexSVD`.
- **Parameter spaces, samplers, and HDF5 I/O**: `Parameter`, `hassamples`, `ParameterSpace`,
  `ParameterSampler`, `CartesianParameterSampler`, `RandomParameterSampler`,
  `QuasiRandomParameterSampler`, `sample`, `h5save`, and `h5load`.
- **Residual-based parameter fitting**: `TrainingProblem`, `train` (minimising squared residuals
  from `ParameterSpace` starting points with an `Optim.FirstOrderOptimizer` and `ForwardDiff`
  gradients), and the extensible `train!` generic.
- **Neural-network data loaders and minibatching**: `DataLoader`, `Batch`, and public
  `ReducedComplexityModeling.ParametricDataLoader` (together with public helpers including
  `number_of_batches`, `accuracy`, `map_to_type`, `map_to_new_backend`, and
  `data_tensors_from_geometric_solution`) for time-series, autoencoder, and parametric `(q, p)`
  trajectory data.

## Installation

`ReducedComplexityModeling.jl` requires Julia 1.12 or later. Install it from the Julia package
manager:

```julia
using Pkg
Pkg.add("ReducedComplexityModeling")
```

## Quick Start

### Reduced-basis modeling with POD

This example also uses `GeometricIntegrators` and `GeometricProblems`, which are not direct
dependencies of `ReducedComplexityModeling`. Install them in the same environment first:

```julia
using Pkg
Pkg.add(["GeometricIntegrators", "GeometricProblems"])
```

Integrate an ODE problem with `GeometricIntegrators`, extract its snapshot matrix, compute a POD
basis, solve the reduced problem, and project the reduced trajectory back to the full state space:

```julia
using GeometricIntegrators
using GeometricProblems.LorenzAttractor
using ReducedComplexityModeling

prob = LorenzAttractor.odeproblem([1.0, 0.0, 0.0]; timespan = (0.0, 1.0))
sol = integrate(prob, ExplicitEuler())
data = GeometricIntegratorData(sol)

alg = POD()
model = ReducedBasisModel(alg, data.snapshot)
reduce!(model, 2, alg)

red_prob = compose(prob, model)
red_sol = integrate(red_prob, ExplicitEuler())
full_sol = project(red_sol, model)
```

### Parameter sampling and neural-network data loading

Build a `ParameterSpace`, save and reload it with HDF5, and draw minibatches from trajectory data
with `DataLoader` and `Batch`:

```julia
using ReducedComplexityModeling

# Cartesian parameter space with HDF5 persistence
ps = ParameterSpace(Parameter(:μ, 0.0, 1.0, 5), Parameter(:ν, 1.0, 2.0, 3))
file = joinpath(mktempdir(), "parameterspace.h5")
h5save(file, ps)
ps_loaded = h5load(ParameterSpace, file)

# Minibatches for time-series training data (dimension × time steps × parameters)
dl = DataLoader(rand(2, 20, 4); suppress_info = true)
batches = Batch(8)(dl)
```

## Documentation and Related Packages

API documentation is hosted at the
[stable](https://JuliaRCM.github.io/ReducedComplexityModeling.jl/stable) and
[latest](https://JuliaRCM.github.io/ReducedComplexityModeling.jl/latest) documentation sites.

`ReducedComplexityModeling.jl` integrates with packages from the JuliaGNI ecosystem:

- [GeometricBase.jl](https://github.com/JuliaGNI/GeometricBase.jl): data and system type axes for
  `TrainingData`.
- [GeometricEquations.jl](https://github.com/JuliaGNI/GeometricEquations.jl): `ODEProblem`
  definitions consumed and produced by `compose`.
- [GeometricSolutions.jl](https://github.com/JuliaGNI/GeometricSolutions.jl): `GeometricSolution`
  trajectories consumed by `GeometricIntegratorData`, `DataLoader`, and `project`, and
  `EnsembleSolution` trajectories consumed by `TrainingData`, `DataLoader`, and
  `ParametricDataLoader`.
- [GeometricMachineLearning.jl](https://github.com/JuliaGNI/GeometricMachineLearning.jl): neural
  network models and training routines consuming `DataLoader`, `ParametricDataLoader`, and `Batch`.

## License

`ReducedComplexityModeling.jl` is licensed under the MIT License; see [LICENSE.md](LICENSE.md).

## Contributing

Contributions are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for git-hook setup and usage.
