# Environment

The project is developed on Windows with WSL2 (Ubuntu 26.04).

## Hardware

| Resource | Available |
| --- | --- |
| RAM | 16 GB, of which 12 GB is assigned to WSL |
| Swap | 16 GB |
| CPU threads | 12 |
| Free disk space | about 400 GB (SSD) |

## Core software

| Software | Version | Purpose |
| --- | --- | --- |
| Docker | 29.1.3 | Runs each tool in its own container |
| Java (OpenJDK) | 21 | Required by Nextflow |
| Nextflow | 26.10.9 | Workflow manager |
| Git | 2.53.0 | Version control |

Bioinformatics tools are not installed locally. They run in containers with fixed versions.

## WSL settings

File `%USERPROFILE%\.wslconfig` on Windows:

```ini
[wsl2]
memory=12GB
swap=16GB
```

## Checking the environment

```bash
bash dev/check_env.sh
```
