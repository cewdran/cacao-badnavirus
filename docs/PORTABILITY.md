# Portability and privacy

The original working notes combined commands, scheduler files, interactive
console output, and absolute institutional paths. The public scripts use a
project-level configuration file and sample manifests instead.

Before running a workflow:

1. Copy `config/config.example.env` to `config/config.env`.
2. Edit only the copied file with local paths, scheduler settings, and resource
   choices.
3. Copy the applicable manifest template and add one row per sample.
4. Create output directories or allow the scripts to create them.

Do not commit `config/config.env`, raw reads, controlled metadata, access tokens,
private host names, or scheduler e-mail addresses. The `.gitignore` file blocks
the most common large and private files, but it is not a substitute for checking
every commit.

## Validation scope

Static validation confirms syntax and the absence of known source identifiers
and absolute institutional paths. Scientific execution still requires the
referenced data, databases, software, and sufficient compute resources.

