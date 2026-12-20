# App package

Put the exported Appian application here (see [Packaging and release](../docs/08-packaging-and-release.md#81-export-the-application)):

- `PRL_Study_Intake.zip`: the exported application
- `database/`: database scripts, if Appian provides them

The package holds the app's design only. Load the fictional sample data with
[`appian-code/PRL_DataLoader.sail`](../appian-code/PRL_DataLoader.sail).
