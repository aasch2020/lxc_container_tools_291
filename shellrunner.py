#!/usr/bin/env python3
"""
manage_container.py
Automates lifecycle of a live-root LXC container:
1. Clone (create) using cloner.sh — only if it doesn't exist
2. Run a command inside the container
3. Optionally merge and/or delete it

Usage:
    python3 manage_container.py <container_name> "<command>" [--merge] [--delete]
"""

import subprocess
import sys
import os

# --- CONFIGURATION ---
SCRIPTS_DIR = "./"  # Change to your actual path
CLONER = os.path.join(SCRIPTS_DIR, "cloner.sh")
MERGE = os.path.join(SCRIPTS_DIR, "merger.sh")
DELETE = os.path.join(SCRIPTS_DIR, "delete.sh")


def container_exists(container):
    """Check if an LXC container exists."""
    result = subprocess.run(
        ["sudo", "lxc-info", "-n", container],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL
    )
    return result.returncode == 0


def run_script(script, container):
    """Run one of the management scripts."""
    if not os.path.exists(script):
        print(f"❌ Script not found: {script}")
        sys.exit(1)

    print(f"▶️ Running: {script} {container}")
    subprocess.run(["sudo", script, container], check=True, stdout=sys.stdout, stderr=sys.stderr)
    print(f"✅ {os.path.basename(script)} completed.\n")


def run_in_container(container, command):
    """Execute a shell command inside the container."""
    print(f"▶️ Executing in container '{container}': {command}")
    try:
        subprocess.run(
            ["sudo", "lxc-attach", "-n", container, "--", "bash", "-c", command],
            check=True
        )
        print(f"✅ Command executed successfully inside {container}.\n")
    except subprocess.CalledProcessError as e:
        print(f"⚠️ Command failed inside container ({e.returncode}).")
        sys.exit(e.returncode)


def main():
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)

    container = sys.argv[1]
    command = sys.argv[2]
    merge_flag = "--merge" in sys.argv
    delete_flag = "--delete" in sys.argv

    created = False

    try:
        # 1. Clone only if container doesn't exist
        if container_exists(container):
            print(f"ℹ️ Container '{container}' already exists. Skipping clone.\n")
        else:
            run_script(CLONER, container)
            created = True

        # 2. Run command in container
        run_in_container(container, command)

        # 3. Merge (optional)
        if merge_flag:
            run_script(MERGE, container)

    finally:
        # 4. Delete (optional)
        if delete_flag:
            run_script(DELETE, container)
        elif created:
            print(f"ℹ️ Container '{container}' created but not deleted (no --delete flag).\n")


if __name__ == "__main__":
    main()
