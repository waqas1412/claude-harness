---
paths:
  - "**/*.tmdl"
  - "**/*.pbir"
  - "**/*.pbip"
  - "**/*.Report/definition/**/*.json"
---
# Power BI Project files: TMDL and PBIR (TMDL compatibility 1200+, PBIR definition.pbir version 4.0)

- Edit only TMDL and PBIR JSON by hand. report.json, mobileState.json, semanticModelDiagramLayout.json and
  diagramLayout.json don't support external edits.
- Save in Power BI Desktop first, edit the files, then choose Apply external changes. Unsaved Desktop edits
  are overwritten.
- Write PBIP text as UTF-8 without BOM, with CRLF line endings.
- Keep .pbi/localSettings.json and .pbi/cache.abf out of Git. unappliedChanges.json is committed by default.
- Leave automatic date tables and diagram metadata alone when editing with external tools.
- Indent TMDL with tabs, one level per nesting level. Indentation defines the object structure.
- Single-quote object names that contain a dot, equals, colon, quote or whitespace, and double any inner quote.
- Indent multi-line DAX one level deeper than its property, or wrap it in triple backtick fences when edge
  whitespace matters.
- Declare each property once across all TMDL files. A duplicate is a parse error, even across files.
- Keep the `ref table` lines in model.tmdl in their order. They preserve collection order and avoid diff churn.
- Keep lineageTag values stable. Without a tag, Power BI keys the object on its name and loses customizations
  on rename.
- Give a copied object a fresh lineageTag. Tags must be unique within their scope.
- Don't rename PBIR page or visual folders casually. Names must be word characters or hyphens, and Desktop
  must restart.
- Build relationships as single-direction, from the one side to the many side, in a star schema.
- Treat crossFilteringBehavior `bothDirections` as a trap: it is slower and can create ambiguous paths. Use
  CROSSFILTER or USERELATIONSHIP in the one measure that needs it.
- Match data types on both relationship columns. A DateTime with a time part won't match a date key.
- Use CALCULATE with no filters to turn row context into filter context for a raw aggregate. A model measure
  reference does this automatically.
- Expect CALCULATE filters to overwrite existing filters on the same column. Wrap the filter in KEEPFILTERS
  to add instead.

Sources: learn.microsoft.com/power-bi/developer/projects (projects-overview, projects-dataset, projects-report);
learn.microsoft.com/analysis-services/tmdl/tmdl-overview; learn.microsoft.com/analysis-services/tom/lineage-tags-for-power-bi-semantic-models;
learn.microsoft.com/power-bi/transform-model/desktop-relationships-understand; learn.microsoft.com/dax/calculate-function-dax
