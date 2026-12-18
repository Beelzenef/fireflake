# Accessibility

FireFlake is committed to making its desktop and mobile interfaces usable by
as many people as possible. This document describes the accessibility features
currently provided and the areas that still need review or improvement.

## Scope

This statement applies to the FireFlake application in this repository,
including the project list, author information, Snowflake steps, scene
editing, and Markdown export.

## Priorities and goals

FireFlake prioritizes clear labels and validation, keyboard and assistive-
technology use, readable layouts at different window sizes, and text that
remains understandable without relying on color. The project also aims to
preserve project content in accessible formats and to document unresolved
barriers honestly.

## Built-in support

FireFlake uses Flutter and Material widgets, which provide the framework's
platform semantics and assistive-technology support. The interface includes:

- Visible text labels for form fields, buttons, tabs, dialogs, and status
  messages.
- Text fields with input labels and validation feedback.
- Tooltips on icon-only actions such as export, move, edit, and delete.
- Material controls, including buttons, text fields, dialogs, and tabs, that
  are intended to participate in Flutter's keyboard and semantics support.
- A scrollable TabBar for moving between project information and the nine
  Snowflake steps.
- Text and status indicators that do not rely on color alone. For example,
  save status includes both an icon and a text label.
- Responsive layouts that adapt to mobile, tablet, and desktop widths.
- UTF-8 Markdown export for users who prefer to read or edit project content
  in another accessible application.

## Supported environments

The repository includes a Windows desktop target, but there is no formal
compatibility matrix or accessibility conformance testing yet. Flutter and
Material provide the baseline platform semantics and controls. The interface
uses responsive breakpoints for narrow and wide layouts, although behavior
with mobile and tablet operating systems and with assistive technologies has
not been verified in this project.

## Known limitations

FireFlake has not yet completed a formal WCAG conformance audit. The following
areas may present barriers and are candidates for further testing and fixes:

- Some project-list entries are implemented as tap targets and may not be fully
  accessible by keyboard or screen reader focus.
- Keyboard navigation and focus order have not been formally tested across
  every screen and dialog.
- Text scaling, high-contrast themes, and zoom have not been formally verified
  at all supported window sizes.
- The application currently uses a light theme and does not provide a dedicated
  dark-theme switch.
- Scene tables and other dense views may be difficult to use at narrow widths
  or with large text.
- Icon-only controls and custom selection states should receive additional
  accessibility-name and screen-reader testing.

These limitations do not mean a feature is intentionally unusable. They mean
that no formal conformance claim or compatibility guarantee is made yet.

## Reporting and response process

The project maintainers are responsible for triaging accessibility reports,
keeping this statement reasonably current, and tracking remediation work.
Reports should be submitted through GitHub Issues and labeled
`accessibility` when the label is available.

When a report is submitted, maintainers should acknowledge it, identify the
task and platform involved, assess reproducibility and impact, and link any
related fix or tracked follow-up issue. The project cannot guarantee a fixed
response or remediation timeline. Reporters may verify a proposed fix when
they are able to test it.

## Testing and development expectations

When changing the interface, contributors should use controls and patterns
that preserve Flutter semantics and should verify:

1. Every action has a visible label or an assistive-text label.
2. Buttons and custom interactive elements have an accessible keyboard path.
3. Dialogs announce their purpose and can be dismissed by keyboard.
4. Form fields have persistent labels and actionable error messages.
5. Text remains readable and controls remain usable at increased text size.
6. Selection, status, required fields, and validation are communicated without
   color alone.
7. Focus order follows the visual layout and returns appropriately after
   dialogs and navigation.

Automated widget tests should include accessibility-specific checks where
available. Manual testing with a screen reader and keyboard is also needed for
Windows, as automated tests cannot verify every assistive-technology behavior.

To run the existing test suite:

```powershell
Set-Location localpath\fireflake\src\fireflake

flutter test
```

## Reporting an accessibility problem

Please report barriers through GitHub Issues:
<https://github.com/Beelzenef/fireflake/issues>

Include as much of the following as possible:

- The screen or action that was difficult to use.
- Your operating system and FireFlake version.
- Your screen reader, magnifier, or other assistive technology.
- Keyboard and mouse steps needed to reproduce the problem.
- Whether the problem occurs at a particular window size or text scale.

The project maintainers will use this information to investigate and, where
possible, add a regression test and an accessible fix.

Do not require a disability disclosure, recording, or screenshot. Those items
are optional; include a screen reader, browser or operating-system name and
version only when they help diagnose the issue.

## Feedback and improvements

Suggestions for improving this statement or the project’s accessibility
practices are welcome. Open a GitHub Issue and include “Accessibility
statement” in the title so maintainers can identify the feedback.