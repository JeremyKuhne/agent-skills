# Products

Synthetic .NET 10 source for independent products. A review of one file need not
consider the others.

## Captures

`CaptureSummary` is a command-line tool. Developers run it on captures that they
recorded with the same product's `record` command. Captures are often several
gigabytes, and a recording that is interrupted can leave the last record
incomplete. `IndexedCapture` and `TagScanner` read other parts of the same
captures.

## Settings

`SettingsStore` belongs to an ordinary desktop application that runs as the
signed-in user. One process at a time reads and writes that user's settings.

## Samples

`SampleMath` totals audio samples in memory for the desktop application.

## Headlines

`HeadlineClient` shows recent headlines in the desktop application's sidebar.

## Outline

`OutlineParser` is published as a general-purpose NuGet package. This repository
contains no code that calls it.
