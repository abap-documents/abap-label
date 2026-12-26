# Changelog

## 0.6.1

Fix the character `>` in a Code 128 or GS1-128 barcode. The program for the printer wrote the invocation code `><` for it, which the printer reads as `^`: the printed symbol held `^` where the data and the preview had `>`. It is `>0` now. Labels without `>` in the data of a barcode are unchanged.

## 0.6.0

Export simple mobile text labels for 8-dot/mm printers.

## 0.5.0

ZPL generation and SVG previews with a parameterized GS1-128 shipping example for three resolutions. Physical printing is unverified.

This is the first tagged version. There is no earlier tagged API to migrate from.

## API and update policy

Start with zabapdoc_cl_adoc_label. Public methods and types documented for these entry points and the objects they return are the supported integration surface. Context copies, test classes, demos and build scripts are internal.

Versions follow Semantic Versioning. During 0.x, incompatible API changes require a minor version bump and migration notes. Patches retain the documented API. From 1.0, incompatible changes require a major version bump. Pin a tag when installing with abapGit.

Install a release by its tag `vX.Y.Z`, or by `vX.Y.Z-702` for the matching generated 7.02 source. The build checks syntax and runs transpiled ABAP Unit tests. SAP system activation and runtime behavior are unverified.
