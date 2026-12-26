- **The test and script environments allow GeometricProblems 0.11, and the test environment allows
  GeometricIntegrators 0.22.** On Julia 1.13 the tests therefore resolve GeometricSolutions 0.8,
  which no version of GeometricIntegrators or GeometricProblems that they allowed before accepts.
  On Julia 1.12 they stay at GeometricProblems 0.10, GeometricIntegrators 0.19 and
  GeometricSolutions 0.7. This replaces the last sentence of the entry on GeometricSolutions 0.8,
  which describes the test environment before this change. The source of the package does not
  change.
