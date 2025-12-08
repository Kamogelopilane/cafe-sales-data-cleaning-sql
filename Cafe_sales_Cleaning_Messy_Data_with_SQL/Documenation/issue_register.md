\# Issue Register



This register documents key data quality issues found in the raw café sales dataset (`raw\_cafe\_sales`).



\## Summary of Issues



| Category                     | Issue Count | Notes                                                  |

|-----------------------------|-------------|--------------------------------------------------------|

| Duplicate Transaction IDs   | X           | Multiple rows share the same transaction ID           |

| Invalid/Missing Transaction ID | X         | NULL, empty, or placeholder values                    |

| Payment Method Variations   | X           | Inconsistent naming (e.g., `Cash`, `CASH`, `ERROR`)   |

| Invalid Transaction Dates   | X           | Mixed formats or placeholder values (`ERROR`, `UNKNOWN`) |

| Numeric Field Issues        | X           | Non-numeric or blank values in quantity, price, total |

| Missing/Invalid Item Names  | X           | NULL, empty, `ERROR`, `UNKNOWN`                       |

| Item Casing Inconsistencies | X           | Same item appears with different casing               |



\## Detailed Detection Queries



\- `2.issue\_detection.sql` includes targeted queries for each issue above.

\- Results used to guide reference table creation and staging logic.

