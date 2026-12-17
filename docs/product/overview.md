# Product scope

The first release focuses on online scams in Spain. Initial examples cover fake bank notices and fake delivery messages received through SMS or WhatsApp. The visitor can read reviewed guidance and start a check anonymously.

## First personal web review

| Journey | What to review |
| --- | --- |
| Check a message | A synthetic example presents warning signs and makes uncertainty visible. Reviewed guidance remains available independently of Maya. |
| Prepare a private draft | The visitor records what happened, reviews the draft, and invokes the browser's print or PDF dialog. The draft stays in browser memory. |
| Find an official route | The visitor selects the appropriate official Spanish channel from reviewed, source-linked guidance. |
| Share a pattern | The visitor writes a separate summary for review. The community preview exercises sample alerts and sharing with synthetic data. |

Check the [app repository](https://github.com/Signal-Echo-Security/signalecho-app) and its owning issues for the behavior available in a particular branch. The [full specification](https://github.com/Signal-Echo-Security/hub-signalecho/blob/develop/SPECS-FULL-SIGNAL-ECHO.md) defines executable review gates and the order for service integration and Android qualification.

## Later capabilities

The personal app will support private saved cases with sign-in through the iot.EraX identity authority. Moderated warnings will expose a reviewed public summary and category. The corporate module will run in iot.EraX Console with Company-scoped authorization. iOS follows the Android review and release work.

## Locales and jurisdiction

The personal interface follows the Harbor Lens locale catalog, including RTL for Arabic, Hebrew, and Urdu. Jurisdiction independently determines official guidance, reporting destinations, and retention. Keep source, jurisdiction, review date, and owner with localized guidance.
