#!/bin/bash
# Check that the development environment is ready for OncoVar.

NEXTFLOW_VERSION="26.10.9"
MIN_MEMORY_GB=11
MIN_DISK_GB=50
failed=0

report() {
    # $1 = 0 if the check passed, $2 = message
    if [ "$1" -eq 0 ]; then
        echo "PASS  $2"
    else
        echo "FAIL  $2"
        failed=1
    fi
}

memory_gb=$(free -g | awk '/^Mem:/ {print $2}')
[ "$memory_gb" -ge "$MIN_MEMORY_GB" ]
report $? "Memory: ${memory_gb} GB (minimum ${MIN_MEMORY_GB} GB)"

disk_gb=$(df -BG --output=avail . | tail -1 | tr -dc '0-9')
[ "$disk_gb" -ge "$MIN_DISK_GB" ]
report $? "Disk visible to Linux: ${disk_gb} GB (minimum ${MIN_DISK_GB} GB)"

docker info > /dev/null 2>&1
report $? "Docker is running"

java -version > /dev/null 2>&1
report $? "Java is installed"

nextflow -version 2> /dev/null | grep -qF "version ${NEXTFLOW_VERSION} "
report $? "Nextflow ${NEXTFLOW_VERSION}"

[ -n "$(git config user.name)" ] && [ -n "$(git config user.email)" ]
report $? "Git name and email are set"

if [ "$failed" -eq 0 ]; then
    echo "Environment is ready."
else
    echo "Environment is not ready. See the FAIL lines above."
fi
exit "$failed"
