# Obsidian Personal Knowledge & Life Archive Installer
# Windows PowerShell 5.1+ / Windows 10
# Safe to rerun: existing files are never overwritten.
[CmdletBinding()]
param(
    [string]$VaultPath = "",
    [switch]$IncludeExamples
)

$ErrorActionPreference = "Stop"

function Write-Utf8NoBom {
    param([string]$Path, [string]$Content)
    $parent = Split-Path -Parent $Path
    if (!(Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    if (Test-Path -LiteralPath $Path) {
        Write-Host "SKIP (already exists): $Path" -ForegroundColor DarkYellow
        return
    }
    $encoding = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $encoding)
    Write-Host "CREATE: $Path" -ForegroundColor Green
}

if ([string]::IsNullOrWhiteSpace($VaultPath)) {
    Write-Host ""
    Write-Host "OBSIDIAN PERSONAL KNOWLEDGE & LIFE ARCHIVE SETUP" -ForegroundColor Cyan
    Write-Host "Enter the full path to your Obsidian vault."
    Write-Host 'Example: C:\Users\YourName\Documents\My Second Brain'
    $VaultPath = Read-Host "Vault path"
}
$VaultPath = [Environment]::ExpandEnvironmentVariables($VaultPath.Trim().Trim('"'))
if ([string]::IsNullOrWhiteSpace($VaultPath)) { throw "No vault path supplied." }

if (!(Test-Path -LiteralPath $VaultPath)) {
    New-Item -ItemType Directory -Path $VaultPath -Force | Out-Null
}
if (!(Get-Item -LiteralPath $VaultPath).PSIsContainer) {
    throw "The selected path is not a folder: $VaultPath"
}

$folders = @(
    "00 Inbox",
    "10 Projects/Active",
    "10 Projects/Completed",
    "20 Areas",
    "20 Areas/Health & Fitness",
    "20 Areas/Home & Life",
    "20 Areas/Work & Career",
    "20 Areas/Relationships",
    "20 Areas/Personal Development",
    "30 Resources",
    "30 Resources/Knowledge",
    "30 Resources/Reference",
    "30 Resources/Reading & Media",
    "40 Archive",
    "50 Life Archive/00 Dashboard",
    "50 Life Archive/01 Timeline",
    "50 Life Archive/02 Life Chapters",
    "50 Life Archive/03 Memories",
    "50 Life Archive/04 People",
    "50 Life Archive/05 Places",
    "50 Life Archive/06 Events",
    "50 Life Archive/07 Reflections",
    "50 Life Archive/08 Family History",
    "50 Life Archive/09 Memoir",
    "60 AI/Instructions",
    "60 AI/Prompts",
    "60 AI/Workflows",
    "70 Journals/Daily",
    "70 Journals/Weekly",
    "70 Journals/Monthly",
    "80 Attachments/Images",
    "80 Attachments/Documents",
    "80 Attachments/Audio",
    "90 System",
    "90 System/Indexes",
    "90 System/Logs",
    "99 Templates"
)

foreach ($folder in $folders) {
    $target = Join-Path $VaultPath $folder
    if (!(Test-Path -LiteralPath $target)) {
        New-Item -ItemType Directory -Path $target -Force | Out-Null
        Write-Host "FOLDER: $folder" -ForegroundColor DarkCyan
    }
}

$rootFiles = @{
"START HERE.md" = @'
# Start Here — Personal Knowledge & Life Archive

Welcome. This vault combines three complementary systems:

1. **Second Brain (PARA):** organise active responsibilities, projects and useful reference material.
2. **LLM Wiki:** maintain connected, well-structured knowledge that AI assistants can help search and maintain.
3. **Life Archive:** preserve personal memories, people, places, events and reflections as source material for a future memoir.

## Where things go

- `00 Inbox` — quick capture; sort during regular reviews.
- `10 Projects` — finite efforts with an outcome.
- `20 Areas` — ongoing responsibilities and life domains.
- `30 Resources` — knowledge and reference material.
- `40 Archive` — inactive projects, areas and resources.
- `50 Life Archive` — personal history and memoir source material.
- `60 AI` — instructions, prompts and workflows for AI assistants.
- `70 Journals` — dated daily, weekly and monthly notes.
- `80 Attachments` — images, documents and audio.
- `90 System` — indexes, logs and vault administration.
- `99 Templates` — reusable note templates.

## A simple daily workflow

1. Capture without worrying about filing in `00 Inbox`.
2. Use the relevant template when creating a durable note.
3. Link people, places, projects, concepts and memories using `[[Wikilinks]]`.
4. Review the Inbox regularly and move notes to their long-term home.
5. For memories, preserve what you actually recall separately from interpretation or external verification.

## Life Archive principles

- Keep one memory per note where practical.
- Use approximate dates when exact dates are unknown; never invent precision.
- Label uncertain details and distinguish memory from inference.
- Preserve your original wording and voice.
- Treat AI-generated connections and prose as suggestions until you approve them.
- Keep sensitive details private and consider other people's privacy.

## AI use

Read `60 AI/Instructions/AI Operating Rules.md` before asking an assistant to work in this vault. The rules are designed for both ChatGPT and Claude. AI should propose changes rather than silently rewrite your source material.

## Obsidian setup

Recommended built-in features:
- Enable **Templates** and set its folder to `99 Templates`.
- Enable **Daily notes** and set its folder to `70 Journals/Daily`.
- Set attachments to `80 Attachments`.
- Consider enabling **Backlinks**, **Outgoing links**, and **Properties view**.

No community plugins are required for the basic system.
'@
"Home.md" = @'
---
type: dashboard
status: active
created: {{date}}
tags:
  - system/dashboard
---

# Personal Knowledge & Life Archive

> Your starting point for knowledge, action and personal history.

## PARA
- [[00 Inbox/Inbox|Inbox]]
- [[10 Projects/Projects Index|Projects]]
- [[20 Areas/Areas Index|Areas]]
- [[30 Resources/Resources Index|Resources]]
- [[40 Archive/Archive Index|Archive]]

## Life Archive
- [[50 Life Archive/00 Dashboard/Life Archive Dashboard|Life Archive Dashboard]]
- [[50 Life Archive/01 Timeline/Life Timeline|Life Timeline]]
- [[50 Life Archive/02 Life Chapters/Life Chapters Index|Life Chapters]]
- [[50 Life Archive/09 Memoir/Memoir Workspace|Memoir Workspace]]

## Journals
- Daily notes: `70 Journals/Daily`
- Weekly reviews: `70 Journals/Weekly`
- Monthly reviews: `70 Journals/Monthly`

## AI & System
- [[60 AI/Instructions/AI Operating Rules|AI Operating Rules]]
- [[90 System/Indexes/Vault Map|Vault Map]]
- [[START HERE|Start Here]]
'@
"00 Inbox/Inbox.md" = @'
---
type: index
status: active
---

# Inbox

Capture first; organise later.

- [ ] Process new notes
- [ ] Add useful links and metadata
- [ ] Move durable notes to their long-term location
- [ ] Archive or delete items that are no longer useful
'@
"10 Projects/Projects Index.md" = "# Projects\n\nActive and completed efforts. A project has a desired outcome and a finish point.\n"
"20 Areas/Areas Index.md" = "# Areas\n\nOngoing responsibilities and standards to maintain.\n"
"30 Resources/Resources Index.md" = "# Resources\n\nReusable knowledge, reference material and learning.\n"
"40 Archive/Archive Index.md" = "# Archive\n\nInactive material retained for future reference.\n"
"50 Life Archive/00 Dashboard/Life Archive Dashboard.md" = @'
---
type: life_archive_dashboard
status: active
---

# Life Archive

A carefully curated record of lived experience, personal history and changing perspective.

## Main indexes
- [[../01 Timeline/Life Timeline|Life Timeline]]
- [[../02 Life Chapters/Life Chapters Index|Life Chapters]]
- [[../03 Memories/Memories Index|Memories]]
- [[../04 People/People Index|People]]
- [[../05 Places/Places Index|Places]]
- [[../06 Events/Events Index|Events]]
- [[../07 Reflections/Reflections Index|Reflections]]
- [[../08 Family History/Family History Index|Family History]]
- [[../09 Memoir/Memoir Workspace|Memoir Workspace]]

## Capture
Use the `Memory`, `Person`, `Place`, `Life Event` and `Reflection` templates in `99 Templates`.

## Editorial principles
- Preserve recollection as recollection; do not convert uncertainty into fact.
- Keep original memories separate from later interpretation.
- Record approximate dates honestly.
- Ask before including sensitive or third-party details in a memoir draft.
'@
"50 Life Archive/01 Timeline/Life Timeline.md" = @'
---
type: life_timeline
status: active
---

# Life Timeline

Use broad periods first. Add links to individual memory and event notes as they are captured. Dates can be approximate.

## Early childhood
- 

## Childhood
- 

## Adolescence
- 

## Early adulthood
- 

## Adulthood
- 

## Recent years
- 

## Undated / uncertain period
- 
'@
"50 Life Archive/02 Life Chapters/Life Chapters Index.md" = "# Life Chapters\n\nCreate a chapter note for each meaningful period or phase. Chapters are editorial groupings, not proof that life unfolded neatly.\n"
"50 Life Archive/03 Memories/Memories Index.md" = "# Memories\n\nIndividual recollections. Prefer one distinct memory per note.\n"
"50 Life Archive/04 People/People Index.md" = "# People\n\nNotes about people in your life. Be respectful with private information and distinguish your recollection from independently verified facts.\n"
"50 Life Archive/05 Places/Places Index.md" = "# Places\n\nHomes, schools, workplaces, neighbourhoods and meaningful locations.\n"
"50 Life Archive/06 Events/Events Index.md" = "# Life Events\n\nSignificant events and milestones, linked to the memories and people involved.\n"
"50 Life Archive/07 Reflections/Reflections Index.md" = "# Reflections\n\nPresent-day interpretations, lessons and questions. Link back to the memories that prompted each reflection.\n"
"50 Life Archive/08 Family History/Family History Index.md" = "# Family History\n\nFamily stories, ancestry and inherited history. Mark oral history and unverified claims clearly.\n"
"50 Life Archive/09 Memoir/Memoir Workspace.md" = @'
---
type: memoir_workspace
status: drafting
---

# Memoir Workspace

This is an editorial workspace, not the canonical store of memories.

## Possible structure
1. Opening / present-day perspective
2. Early childhood
3. School and adolescence
4. Early adulthood
5. Relationships and family
6. Work and identity
7. Interests, passions and turning points
8. Challenges and change
9. What I understand now

## Chapter drafts
Create chapter drafts here or in separate notes. Cite source memories with wikilinks. Mark gaps, uncertain chronology and composite narrative choices explicitly.

## Editorial checklist
- [ ] Every factual scene is supported by a source memory or marked as reconstructed.
- [ ] AI has not invented dialogue, thoughts or sensory details.
- [ ] Conflicting recollections remain visible rather than silently resolved.
- [ ] Sensitive material and details about other people have been reviewed.
- [ ] The narrator's perspective at the time is distinguished from present-day reflection.
'@
"60 AI/Instructions/AI Operating Rules.md" = @'
# AI Operating Rules — ChatGPT and Claude

You are assisting with a personal knowledge system and life archive. Treat the vault as the user's source material, not as permission to invent missing information.

## Core rules
1. Read `START HERE.md` and this file before proposing structural changes.
2. Preserve the user's original wording and source notes.
3. Do not invent memories, dates, dialogue, motives, emotions, relationships or sensory details.
4. Distinguish:
   - **Recollection:** what the user says they remember.
   - **Inference:** a plausible interpretation, explicitly labelled.
   - **External fact:** information verified from a cited source.
   - **Reflection:** the user's present-day meaning or interpretation.
5. Use approximate dates and a `date_precision` value when exact dates are unknown.
6. Never silently resolve contradictions. Record both versions and ask the user.
7. Suggest wikilinks and metadata, but do not mass-edit or delete canonical notes without explicit approval.
8. Do not move or rename existing notes unless asked.
9. Keep private and third-party information out of shareable memoir drafts unless the user approves.
10. When drafting memoir prose, link or list the source notes used. Flag any unsupported connective prose.

## Preferred workflow
- Search existing notes before creating a new one.
- Avoid duplicates; propose merging when two notes overlap.
- Draft new notes in `00 Inbox` or a clearly labelled draft area.
- Use templates in `99 Templates`.
- Provide a concise change summary and list files proposed for creation or modification.
- Ask before making irreversible or broad changes.

## Memoir-specific safeguards
- Do not write in a way that makes uncertain memories sound certain.
- Do not fabricate quotations or conversations.
- Do not attribute motives to other people as fact.
- Keep contemporaneous perspective distinct from hindsight.
- Preserve ambiguity where the source material is ambiguous.
'@
"90 System/Indexes/Vault Map.md" = @'
# Vault Map

| Folder | Purpose |
|---|---|
| 00 Inbox | Unprocessed capture |
| 10 Projects | Finite efforts |
| 20 Areas | Ongoing responsibilities |
| 30 Resources | Reusable knowledge |
| 40 Archive | Inactive material |
| 50 Life Archive | Memories, people, places, events and memoir |
| 60 AI | Assistant instructions, prompts and workflows |
| 70 Journals | Daily, weekly and monthly notes |
| 80 Attachments | Media and documents |
| 90 System | Indexes and administration |
| 99 Templates | Reusable note templates |

See [[START HERE]] for operating guidance.
'@
}

foreach ($relative in $rootFiles.Keys) {
    Write-Utf8NoBom -Path (Join-Path $VaultPath $relative) -Content $rootFiles[$relative]
}

$templateFiles = @{
"99 Templates/Memory.md" = @'
---
type: memory
status: captured
created: "{{date:YYYY-MM-DD}}"
date: 
date_precision: unknown
life_period: 
people: []
places: []
related_events: []
source: personal_recollection
confidence: 
privacy: private
memoir_candidate: false
tags:
  - life/memory
---

# {{title}}

## The recollection
Write what you remember in your own words. Keep uncertainty visible.

## Context
- Approximate age / date:
- Where:
- Who was there:

## Details I remember
- What happened:
- What I saw / heard / smelled / felt (only if genuinely remembered):
- What stands out:

## What I am unsure about
- 

## Present-day reflection
What does this memory mean to me now? Keep this separate from the original recollection.

## Related notes
- 
'@
"99 Templates/Person.md" = @'
---
type: person
status: active
created: "{{date:YYYY-MM-DD}}"
relationship: 
periods_known: []
related_memories: []
privacy: private
tags:
  - life/person
---

# {{title}}

## Who they are in my story
Describe the relationship in your own words.

## Memories and experiences
- 

## What I know / what I have been told
Distinguish personal knowledge from family stories or assumptions.

## Reflections
- 
'@
"99 Templates/Place.md" = @'
---
type: place
status: active
created: "{{date:YYYY-MM-DD}}"
place_type: 
periods: []
related_memories: []
privacy: private
tags:
  - life/place
---

# {{title}}

## Description
What do I remember about this place?

## Period and context
- Approximate dates:
- People associated:

## Memories
- 

## Significance
- 
'@
"99 Templates/Life Event.md" = @'
---
type: life_event
status: captured
created: "{{date:YYYY-MM-DD}}"
date: 
date_precision: unknown
life_period: 
people: []
places: []
related_memories: []
source: 
confidence: 
privacy: private
memoir_candidate: false
tags:
  - life/event
---

# {{title}}

## What happened
Separate what is remembered from what is documented or inferred.

## Context
- Before:
- During:
- After:

## Impact at the time
- 

## Looking back
- 

## Related notes
- 
'@
"99 Templates/Reflection.md" = @'
---
type: reflection
status: captured
created: "{{date:YYYY-MM-DD}}"
related_memories: []
related_people: []
topic: 
privacy: private
tags:
  - life/reflection
---

# {{title}}

## What prompted this reflection
- 

## What I thought then
- 

## What I think now
- 

## What has changed?
- 

## Open questions
- 
'@
"99 Templates/Life Chapter.md" = @'
---
type: life_chapter
status: outlining
period: 
start_date: 
end_date: 
date_precision: approximate
key_people: []
key_places: []
memories: []
memoir_status: outline
tags:
  - life/chapter
---

# {{title}}

## Overview
What characterises this period?

## Chronology
- 

## People and places
- 

## Memories to explore
- 

## Themes
- 

## What I understood at the time
- 

## What I understand now
- 

## Gaps and uncertainties
- 
'@
"99 Templates/Project.md" = @'
---
type: project
status: active
created: "{{date:YYYY-MM-DD}}"
due: 
area: 
tags:
  - para/project
---

# {{title}}

## Outcome
What does done look like?

## Next actions
- [ ] 

## Notes
- 
'@
"99 Templates/Resource.md" = @'
---
type: resource
status: evergreen
created: "{{date:YYYY-MM-DD}}"
source: 
tags:
  - para/resource
---

# {{title}}

## Summary
- 

## Key points
- 

## Connections
- 
'@
"99 Templates/Daily Note.md" = @'
---
type: daily_note
date: "{{date:YYYY-MM-DD}}"
---

# {{date:dddd, D MMMM YYYY}}

## Today
- 

## Notes
- 

## Reflection
- 
'@
}

foreach ($relative in $templateFiles.Keys) {
    Write-Utf8NoBom -Path (Join-Path $VaultPath $relative) -Content $templateFiles[$relative]
}

$promptFiles = @{
"60 AI/Prompts/Memory Interview.md" = @'
# Memory Interview Prompt

Act as a patient, curious oral-history interviewer. Help me explore a memory without leading me or supplying details.

- Ask one question at a time.
- Start with open questions, then gently explore sensory details only if I genuinely recall them.
- Do not suggest events, emotions or dialogue as if they happened.
- Help me distinguish direct recollection, family stories, inference and uncertainty.
- Ask about approximate age, date, place and people only when useful.
- Allow me to say "I don't remember".
- At the end, produce a draft using the Memory template. Preserve my wording and mark uncertainties.
- Do not add invented connective details.
'@
"60 AI/Prompts/Memoir Chapter Draft.md" = @'
# Memoir Chapter Draft Prompt

Using only the linked and approved source notes, prepare a memoir chapter draft.

Requirements:
1. List the source notes used.
2. Preserve the narrator's voice and distinguish then-versus-now perspective.
3. Do not invent scenes, dialogue, motives, thoughts, dates or sensory details.
4. Mark gaps and uncertain chronology with editorial notes.
5. Do not turn inference into fact.
6. Flag sensitive details about living people for review.
7. Keep the draft clearly labelled as a draft pending the author's approval.
'@
"60 AI/Prompts/Weekly Archive Review.md" = @'
# Weekly Archive Review Prompt

Review new and recently edited notes.

Return:
- Possible duplicate notes.
- Missing or inconsistent metadata.
- Suggested wikilinks.
- Memories that may belong on the timeline.
- Questions that could help clarify a recollection.
- Potential memoir themes.

Do not modify canonical notes. Present suggestions for approval.
'@
}

foreach ($relative in $promptFiles.Keys) {
    Write-Utf8NoBom -Path (Join-Path $VaultPath $relative) -Content $promptFiles[$relative]
}

if ($IncludeExamples) {
    $example = @'
---
type: memory
status: example
date: 1980
date_precision: approximate
life_period: childhood
source: illustrative_example
confidence: low
privacy: private
memoir_candidate: false
tags:
  - life/memory
---

# Example memory note — remove or replace

This is a structural example only, not a real memory. Replace it with your own recollection or delete it.
'@
    Write-Utf8NoBom -Path (Join-Path $VaultPath "50 Life Archive/03 Memories/EXAMPLE - Replace me.md") -Content $example
}

Write-Host ""
Write-Host "Setup complete." -ForegroundColor Green
Write-Host "Vault: $VaultPath"
Write-Host "No existing files were overwritten."
Write-Host "Next: open this folder as a vault in Obsidian and read START HERE.md."
