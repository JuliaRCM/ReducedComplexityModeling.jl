using ExplicitImports
using ReducedComplexityModeling
using Test

# Each name in an ignore tuple carries its owner in a comment.
const NON_PUBLIC_IMPORTS = (
    :AbstractDataType,  # GeometricBase
    :AbstractSystem,    # GeometricBase
    :H5DataStore       # HDF5
)

const NON_PUBLIC_QUALIFIED = (
    :FirstOrderOptimizer,  # Optim
    :Options,              # Optim
    :converged,            # Optim
    :minimizer,            # Optim
    :gradient,             # ForwardDiff
    :gradient!,            # ForwardDiff
    :name,                 # HDF5
    :zeros                 # KernelInterface (accessed via KernelAbstractions)
)

const NON_OWNER_QUALIFIED = (
    :zeros,  # KernelInterface, accessed as KernelAbstractions.zeros
)

test_explicit_imports(ReducedComplexityModeling;
    no_implicit_imports = false,  # package still uses implicit imports
    all_explicit_imports_are_public = (; ignore = NON_PUBLIC_IMPORTS),
    all_qualified_accesses_are_public = (; ignore = NON_PUBLIC_QUALIFIED),
    all_qualified_accesses_via_owners = (; ignore = NON_OWNER_QUALIFIED))
