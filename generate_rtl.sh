# Copyright (c) 2026 Niels Wieser, TU Darmstadt
# SPDX-License-Identifier: MIT

# FuseSoC scans --cores-root recursively. If a full Ibex checkout (e.g. a COCO
# or eLIMInate clone) is placed inside this repository, its duplicate
# lowrisc:ibex:ibex_top / ibex_core cores shadow ours and the wrong core is
# synthesized. Keep baseline checkouts outside the repository.
if [ -d COCO ] || [ -d ibex_eliminate ]; then
    echo "WARNING: COCO/ or ibex_eliminate/ found in the repository." >&2
    echo "         Move them outside the repo; FuseSoC would use their ibex cores." >&2
fi

fusesoc --cores-root=. run --target=lint --setup lowrisc:ibex:synthesis_system
python3 vc_to_tcl.py