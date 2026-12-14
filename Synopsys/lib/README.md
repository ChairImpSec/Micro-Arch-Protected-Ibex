# Nangate 45 nm library (bundled, fast corner)

`nangate_45nm/NangateopenCellLibrary_fast.db` is the Nangate 45 nm Open Cell
Library in Synopsys DB format, fast corner. It is the library used for all
area/timing results in the paper.

It is included here so that reviewers can run the flow without installing the
library themselves. The typical and slow corners are optional and are not
bundled; if they are present in `NANGATE_DIR` the setup file picks them up
automatically.

The Nangate Open Cell Library is a third-party library, not part of this
work; it remains under its original terms. See the Nangate/FreePDK45
distribution for the license text.
