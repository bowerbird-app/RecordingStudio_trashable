# Recording Studio Trashable

Recording Studio Trashable is the opt-in trash, restore, purge, retention, and mounted trash-bin addon for `RecordingStudio`.

It extracts trash behavior from RecordingStudio core into addon-owned APIs without forcing a global default scope on host apps.

## What the gem provides

- gem name: `recording_studio_trashable`
- Ruby namespace: `RecordingStudioTrashable`
- capability opt-in through `RecordingStudio::Capabilities::Trashable.to`
- namespaced lifecycle methods on `RecordingStudio::Recording`
  - `recording_studio_trashable_trash!`
  - `recording_studio_trashable_restore!`
  - `recording_studio_trashable_purge!`
- a `:trashable` recording filter so `Recording.kept` and `RecordingStudio.kept_sql` skip trashed rows
- trash-bin scopes on every Recording (`trashed`, trash roots, trash bin), `trashed?` / `kept?` predicates, and `void_recording!`, which sets `trashed_at` through `update_columns` on the recording and its descendants
- lightweight `require "recording_studio_trashable/query"` for sibling gems that need those helpers without the engine, importmap, capability, CopyHelper, or metrics
- subtree trash bins with restore, purge, and retention settings UI
- Recording Studio API capability actions (`trashable_trash`, `trashable_restore`, `trashable_purge`, `trashable_list_trash_bin`) when `recording_studio_api` is loaded
- optional RecordingStudioAccessible authorization integration
- addon-owned migrations for `trashed_at`, `trash_root`, and retention settings

## Installation

Add the gems to your host app. This addon requires Recording Studio 7.0 or newer, below 8.0, and Flatpack 0.1.315 or newer:

```ruby
gem "recording_studio"
gem "recording_studio_trashable"
```

Then run:

```bash
bundle install
bin/rails generate recording_studio_trashable:install
bin/rails generate recording_studio_trashable:migrations
bin/rails db:migrate
```

Ordinary `Recording` queries still return trashed rows. Call `RecordingStudio::Recording.kept` when the query should skip them. The engine registers that filter once, at boot. Do not register it from `to_prepare`. That callback runs on every reload. Requires Recording Studio `>= 7.0`, `< 8.0`.

A host that has not run Trashable's migration has no `trashed_at` column. `kept` and `kept_sql` then leave the relation alone and do not raise. The same is true when the database does not exist yet (`ActiveRecord::NoDatabaseError`), which covers `db:create` and `assets:precompile`. Any other ActiveRecord error raises.

## Setup

Mount the engine if you did not use the install generator:

```ruby
mount RecordingStudioTrashable::Engine, at: "/recording_studio_trashable"
```

Configure RecordingStudio normally and then configure Trashable defaults:

```ruby
RecordingStudio.configure do |config|
  config.recordable_types = %w[Workspace Project Folder Page]
  config.actor = -> { Current.actor }
end

class Workspace < ApplicationRecord
  recording_studio_recordable label: "Workspace", plural_label: "Workspaces", root: true
end

class Project < ApplicationRecord
  recording_studio_recordable label: "Project", plural_label: "Projects",
                              root: false, allowed_parent_types: ["Workspace"]
end

class Folder < ApplicationRecord
  recording_studio_recordable label: "Folder", plural_label: "Folders", root: false,
                              allowed_parent_types: %w[Workspace Project Folder]
end

class Page < ApplicationRecord
  recording_studio_recordable label: "Page", plural_label: "Pages", root: false,
                              allowed_parent_types: %w[Workspace Project Folder Page]
end

RecordingStudioTrashable.configure do |config|
  # nil uses RecordingStudio.configuration.layout, then "recording_studio/default_layout".
  # A String names a layout. false renders no layout. A callable is invoked as call(controller:).
  config.layout = nil
  config.authorization_roles = {
    trash: :edit,
    restore: :edit,
    purge: :admin,
    settings: :admin,
    trash_bin: :edit
  }
  config.default_purge_after_days = nil
  config.allow_user_retention_settings = false
  config.retention_purge_actor_resolver = -> { User.find_by!(email: "system@example.com") }
end
```

This gem does not keep a hook registry. Register host hooks on `RecordingStudio.configuration.hooks`. Trash, restore, and purge do not run those hooks.

## Adding to a recordable

Recordables stay opt-in. Include the capability only on the recordable models that should be trashable:

```ruby
class Page < ApplicationRecord
  recording_studio_recordable label: "Page", plural_label: "Pages", root: false,
                              allowed_parent_types: %w[Workspace Project Folder Page]

  include RecordingStudio::Capabilities::Trashable.to(purge_after_days: 14)
end
```

That registers the addon capability on `Page` while leaving other recordables, such as `Folder`, unchanged.

## Lifecycle methods

The addon intentionally uses addon-owned method names on `RecordingStudio::Recording`:

```ruby
recording.recording_studio_trashable_trash!(
  actor: Current.actor,
  impersonator: Current.impersonator,
  metadata: { reason: "cleanup" }
)

recording.recording_studio_trashable_restore!(actor: Current.actor)
recording.recording_studio_trashable_purge!(actor: Current.actor)
```

- trash, restore, and purge operate on the targeted recording subtree.
- direct trash marks the targeted recording as a `trash_root` and hides cascade-trashed descendants from the trash bin.
- restore clears cascade-trashed descendants but leaves nested `trash_root` branches trashed until they are restored directly.
- purge only deletes recordings that are already trashed; active recordings must be trashed first.
- a denied trash, restore, or purge raises `RecordingStudio::AuthorizationError`. Argument bugs still raise `ArgumentError`.
- purge destroys descendants before parents and logs `purged` before deletion. Because purge then removes the recording and its attached events, that log entry is not durable audit history unless the host app copies it to an external audit store.

## Query helpers

There is no `default_scope`. Skip trashed rows with core's kept filter:

```ruby
RecordingStudio::Recording.kept
RecordingStudio::Recording.kept.where(...)

# Raw SQL joins. Core quotes the alias, then asks the :trashable filter for SQL.
RecordingStudio.kept_sql("child")
# => "(\"child\".trashed_at IS NULL)"

RecordingStudio::Recording.recording_studio_trashable_trashed
RecordingStudio::Recording.recording_studio_trashable_trash_roots
RecordingStudio::Recording.recording_studio_trashable_trash_bin
```

`kept_sql` takes one SQL identifier. Core quotes it. A dotted name, a quoted name, or `nil` raises. For a partial index that is already on `recording_studio_recordings`, keep the unqualified `trashed_at IS NULL` literal.

Predicates (available on every `Recording` once this gem is installed):

```ruby
recording.recording_studio_trashable_trashed?
recording.recording_studio_trashable_kept?
```

Writes:

```ruby
# User-facing subtree trash (capability, auth, events, trash_root, purge_at)
recording.recording_studio_trashable_trash!(actor: Current.actor)

# System void. update_columns on this row and its descendants.
# No validations, callbacks, capability check, auth, event, trash_root, or purge_at.
RecordingStudioTrashable.void_recording!(recording, time: Time.current)
recording.recording_studio_trashable_void!(time: Time.current)
```

Do not add `default_scope { where(trashed_at: nil) }`. Call `.kept` on the queries that should hide trash. Trash-bin scopes unscope `trashed_at` so they still see trashed rows when the caller started from `.kept`.

`recording_studio_trashable_trash_roots` returns only explicitly trashed subtree roots.

`recording_studio_trashable_trash_bin` orders those trash roots by `trashed_at DESC` so cascade-trashed descendants do not flood the trash UI.

### Sibling gem query-only opt-out

Sibling gems that only need trash scopes, predicates, or `void_recording!` should load the query entry point instead of the full engine. That path registers the `:trashable` recording filter and does not register importmap/asset paths, the `:trashable` capability, CopyHelper, trash metrics, or require `flat_pack` / `recording_studio_metrics` at runtime.

In the sibling gemspec:

```ruby
spec.add_dependency "recording_studio_trashable", "~> 1.0"
```

In the sibling library (not the host Gemfile auto-require):

```ruby
require "recording_studio_trashable/query"

RecordingStudio.kept_sql("child")
# => "(\"child\".trashed_at IS NULL)"

recording.recording_studio_trashable_kept?
RecordingStudio::Recording.kept
RecordingStudioTrashable.void_recording!(recording, time: Time.current)
```

If the sibling ships as a Bundler Gemfile entry that would otherwise auto-require the gem name, pin `require: false` and keep the explicit `require "recording_studio_trashable/query"` line above. Hosts and products that want the full trash UI keep `require "recording_studio_trashable"` (the default); that path stays unchanged.

### Sibling gem `trashed_at` mapping

Trashable owns `trashed_at` reads and writes for sibling gems. Replace raw `trashed_at: nil` filters with `Recording.kept` or `RecordingStudio.kept_sql`. Keep each gem's column-existence check so a host without Trashable still boots. `Recording.kept` adds `trashed_at IS NULL`. It does not unscope an earlier `trashed_at` condition.

**Dependencies:** `accessible`, `api`, `Embeddable`, `admin`, `Oauth`, `support`, and `presskits` should add `recording_studio_trashable`, `"~> 1.0"` and `require "recording_studio_trashable/query"` when they only need the filter, predicates, or `void_recording!`.

| Sibling call site | Replace with |
| --- | --- |
| **accessible** `audience_query` / `authorization_class_methods` / `direct_access_query` / `access_grant_integrity` `scope.where(trashed_at: nil)` **(conditional)** | Keep the column-existence check, then `scope.kept` |
| **accessible** `access_record_lifecycle` / `dependent_access` `recording.trashed_at.nil?` **(conditional)** | Keep `respond_to?(:trashed_at)`, then `recording.recording_studio_trashable_kept?` |
| **api** `api_access_token` / `api_credential` / `token_authentication_base` `recording.trashed_at.nil?` / `.present?` **(conditional)** | `recording.recording_studio_trashable_kept?` / `recording.recording_studio_trashable_trashed?` when Trashable is loaded |
| **api** `access_management_policy` / `integration` `.where(..., trashed_at: nil)` **(conditional)** | Drop the `trashed_at:` key and chain `.kept` |
| **api** `accessible_recording_scope` `WHERE child.trashed_at IS NULL` **(conditional)** | `WHERE #{RecordingStudio.kept_sql("child")}` |
| **api** `admin/queries/api_access_clients_query.rb` relation `.where(..., trashed_at: nil)` **(conditional)** | Chain `.kept` |
| **api** `admin/queries/api_access_clients_query.rb` `#{recordings_table}.trashed_at IS NULL` **(conditional)** | `#{RecordingStudio.kept_sql(recordings_table)}`. The argument is one identifier. Core quotes it. |
| **api** `admin/queries/api_access_clients_query.rb` `WHERE child.trashed_at IS NULL` **(conditional)** | `WHERE #{RecordingStudio.kept_sql("child")}` |
| **Embeddable** `embed.rb` / `recording_methods.rb` `.where(..., trashed_at: nil)` **(conditional)** | `.kept.where(...)` when Trashable is present |
| **Embeddable** migration partial index `... AND trashed_at IS NULL` (unqualified) | Keep the unqualified `trashed_at IS NULL` literal. Do not pass `nil` to `kept_sql`. |
| **admin** `section_recording_resolver.rb` `unscoped.find_by(..., trashed_at: nil)` **(conditional)** | `RecordingStudio::Recording.kept.find_by(...)` |
| **admin** admin_root `find_by(..., trashed_at: nil)` **(conditional)** | `RecordingStudio::Recording.kept.find_by(...)` |
| **Oauth** `void_oauth_authorization` `access_recording.update_columns(trashed_at: time, updated_at: time)` **(conditional)** | `RecordingStudioTrashable.void_recording!(access_recording, time: time)`. Same `update_columns` write, and descendants are voided too. Do not use `recording_studio_trashable_trash!`. |
| **Oauth** `admin/oauth_clients_controller.rb` `unscoped.find_by(..., trashed_at: nil)` **(conditional)** | `RecordingStudio::Recording.kept.find_by(...)` |
| **Oauth** `integration` / `create_oauth_authorization` / `oauth_authorization` `trashed_at.nil?` / `.present?` / `.where(..., trashed_at: nil)` **(conditional)** | `recording_studio_trashable_kept?` / `recording_studio_trashable_trashed?` / `.kept` |
| **presskits** `facts_section.rb` / `quote_section` components / `credits.rb` `child.trashed_at.present?` / `trashed_at.nil?` / `{ trashed_at: nil, ... }` | `recording_studio_trashable_trashed?` / `recording_studio_trashable_kept?` / `.kept` |
| **presskits** `quote_order.rb` / `metrics.rb` / `quotes_controller.rb` / `quote_images_controller.rb` `{ trashed_at: nil, ... }` / `.where(..., trashed_at: nil)` | Drop the `trashed_at:` key and chain `.kept` |
| **support** `support_section` join `AND #{table}.trashed_at IS NULL` | `AND #{RecordingStudio.kept_sql(table)}` |
| **support** hash filters in `api/lookup.rb` / `pages/lookups.rb` / `pages/counts.rb` / `sections.rb` / `sections/lookups.rb` / `admin/queries.rb` `{ trashed_at: nil, ... }` / `.where(trashed_at: nil)` | Drop the `trashed_at:` key and chain `.kept` |

## Events and action names

Trashable logs through `RecordingStudio.record!` via `RecordingStudio::Recording#log_event!`.

The addon uses:

- `trashed`
- `restored`
- `purged`

`purged` is used instead of core's older `deleted` wording so permanent delete events remain distinguishable from the addon-owned soft-delete lifecycle during the extraction period.

## Authorization

By default the addon behaves like this:

- a custom resolver runs first and can allow or deny explicitly
- otherwise, if `RecordingStudioAccessible.authorized?` is loaded, authorization delegates to that adapter
- RecordingStudio core no longer provides a core `RecordingStudio::Services::AccessCheck` fallback
- if no resolver or Accessible authorizer is available, Trashable denies by default
- built-in Accessible integration can be disabled entirely
- host apps can explicitly allow permissive fallback with `config.allow_unconfigured_authorization = true`

```ruby
RecordingStudioTrashable.configure do |config|
  config.use_recording_studio_accessible = false
  config.authorization_resolver = lambda do |action:, actor:, recording:, **|
    actor.present? && action != :purge
  end
end
```

Default roles:

- trash: `:edit`
- restore: `:edit`
- purge: `:admin`
- settings: `:admin`
- trash bin: `:edit`

## Recording Studio API

When Recording Studio API is loaded, this gem registers capability actions on every named API. There is no runtime gemspec dependency on the API gem.

| Action | HTTP | Role | Domain method |
| --- | --- | --- | --- |
| `trashable_trash` | POST | `:edit` | `recording_studio_trashable_trash!` |
| `trashable_restore` | POST | `:edit` | `recording_studio_trashable_restore!` |
| `trashable_purge` | POST | `:admin` | `recording_studio_trashable_purge!` |
| `trashable_list_trash_bin` | GET | `:edit` | `SubtreeQuery.trashed_recordings_for_query` |

Capability OpenAPI titles stay Trash, Restore, Purge, and List trash bin. Each action's OpenAPI metadata includes `tag_suffix: "Trash"`. MCP uses that suffix to group a type's actions under a heading such as Video Trash.

MCP reads a per-type title from `openapi_for(type:, action:)`. The title is the verb plus the recordable label, lowercased. A page is "Trash page", "Restore page", "Purge page", and "List page trash bin". A press center is "Trash press center" and "List press center trash bin". A type that is not in `recordable_types` returns nil, and MCP keeps the capability title.

Replace the OpenAPI title and description for one type when the derived words are wrong. The override wins on the API document. Other types keep the derived title and the shared description. The capability title stays the short verb. MCP tool descriptions stay on `McpCopy::Copy` and do not use this override. A title override still reaches the MCP tool.

```ruby
RecordingStudioTrashable::Api.override_openapi(
  type: "Page",
  action: :trashable_trash,
  title: "Bin this page",
  description: "Moves this page, and everything under it, to the trash."
)

RecordingStudioTrashable::Api.openapi_for(type: "Page", action: :trashable_trash)
```

MCP calls them through the generic `capability_action` path. Recording Studio API resolves the recording before the handler. `trashable_trash` sees kept recordings only, so trashing an item that is already in the trash is not found. `trashable_restore` and `trashable_purge` pass `include_trashed: true` with `trashed_semantics` `:restore` and `:destroy`, then authorize `:edit` and `:admin`. `trashable_list_trash_bin` passes `include_trashed: true` so the bin can be opened on a trashed parent, then authorizes `:edit`. It also calls `RecordingStudioTrashable.authorized?(action: :trash_bin, ...)`, so a host `authorization_resolver` is honoured the same way as the trash bin screen. Handlers still look the recording up on `access_grant.accessible_recordings(include_trashed: true)`.

`trashable_restore` and `trashable_purge` take an optional `recording_id`. That id comes from a List trash bin record. When you pass it, the action resolves it only among trash roots in the path recording's subtree (the same set List trash bin returns) and runs restore or purge on that item. The route role on the parent still applies, and `RecordingStudioTrashable.authorized?` must allow `:edit` for restore or `:admin` for purge on the resolved item. An id outside that set is not found. Omit `recording_id` to restore or purge the recording in the path. Restore and purge run on a recording that is already trashed even when that type does not opt into trashable. Trash still requires the capability.

Enable a type on the API as usual. Types that include `RecordingStudio::Capabilities::Trashable.to` get these actions when `auto_capability_actions` is on:

```ruby
RecordingStudioApi.register_recordable_type_api(
  "Page",
  operations: %i[show],
  serializer: ->(page, **) { { title: page.title } },
  output_keys: %i[title]
)
```

`trashable_list_trash_bin` accepts `q` (search, stripped), `page`, and `per_page` (default 25, capped at 100). Results are `trashed_at DESC`, then `id DESC`, matching the HTML trash bin. `trashable_trash` and `trashable_restore` return the same declared resource fields as show for that recording, including fields that depend on the caller's grant. Each trash-bin record is that same resource, plus `label` and `recordable_type`. `label` is the recordable title, then its name, then `"<Type> #<first 8 of id>"`. `trashable_purge` returns `id` and `purged`. Site-wide trash metrics stay on the operations API through `RecordingStudioTrashable::Metrics.register!` and are unchanged.

## MCP tools

When Recording Studio MCP 0.45 or newer is loaded, `RecordingStudioTrashable::Api.register!` registers one named tool per trashable type. The gem does not depend on MCP. If MCP is absent, that call does nothing.

Recording Studio MCP names each tool. Trash, restore, and purge pass those verbs to `RecordingStudioMcp.tool_name`. The trash bin tool is that list name plus `_trash_bin`, so a declared plural label is used. `Page`, whose plural label is Pages, becomes `trash_page`, `restore_page`, `purge_page`, and `list_pages_trash_bin`. A plural label of "Press centres" becomes `list_press_centres_trash_bin`. `Admin::Page` uses the same names as `Page`. Set `public_name` on the API registration only when two trashable types would share that name. This gem does not set `public_name`.

| API action | Tool |
| --- | --- |
| `trashable_trash` | `trash_<type>` |
| `trashable_restore` | `restore_<type>` |
| `trashable_purge` | `purge_<type>` |
| `trashable_list_trash_bin` | `list_<plural type>_trash_bin` |

`<type>` in that table is the singular public type MCP uses, such as `page`. The trash bin tool uses MCP's plural, such as `pages`.

`trash_<type>` moves the item and everything under it to the trash. The item must still be active. `restore_<type>` brings the item back, and it brings back the children that were trashed with it. The item must already be in the trash. `purge_<type>` permanently deletes the item and its children. It only works on an item that is already in the trash. If a child is still active, nothing is deleted. `list_<plural type>_trash_bin` lists trash roots so restore and purge have an id.

MCP tool descriptions come from `McpCopy::Copy`. They do not fall back to the OpenAPI description, and an `override_openapi` description does not replace them. A title override still replaces the MCP tool title. The capability action names stay `trashable_trash`, `trashable_restore`, `trashable_purge`, and `trashable_list_trash_bin`. Those names are not MCP tool names. This gem does not register `capability_action`.

## Mounted UI

Mounted routes:

- `/recording_studio_trashable`
- `/recording_studio_trashable/recordings/:recording_id/trash_bin`
- `/recording_studio_trashable/recordings/:recording_id/retention_setting/edit`
- restore/purge/trash member routes for individual recordings

The mounted views are FlatPack-first and intentionally light on custom markup.

The trash bin search field uses the Stimulus controller `recording-studio-trashable--live-search`. That file is pinned under `controllers/recording_studio_trashable` with `preload: false`. Host pages do not modulepreload it. A host that eager-loads `controllers/` still registers the controller. A host that lazy-loads controllers fetches the file on first use.

The trash bin lists only `trash_root` recordings in the selected subtree. Descendants trashed by cascade stay hidden until their nearest explicit trash root is restored or purged.

The Type column shows the recordable's human name from `model_name.human`. Translate it with that model's `activerecord.models` key. `Demo::PressClipping` shows Press clipping. Set `activerecord.models.demo/press_clipping` to replace that name. A class name that cannot be resolved shows the titleized last segment. `Missing::PressClipping` shows Press Clipping.

### Lifecycle responses

- standard lifecycle form posts redirect back to `back_path` when supplied
- when `back_path` is omitted, the controller falls back to the referrer and then a safe engine path
- async callers can request JSON with `async: true` or a JSON format request

For example, a synchronous form can just post the action and rely on the browser referrer for the default redirect-back behavior:

```erb
<%= form_with url: recording_studio_trashable.trash_recording_path(recording),
              method: :patch,
              data: { turbo: false } do %>
  <%= render FlatPack::Button::Component.new(text: "Trash", style: :primary, type: "submit") %>
<% end %>
```

## Retention

Retention settings are stored in the addon-owned `recording_studio_trashable_retention_settings` table and scoped to a subtree root recording. Trashable also owns the `trashed_at`, `trash_root`, and `purge_at` columns it adds to `recording_studio_recordings`.

`purge_at` is the moment a trashed row becomes eligible for automatic purge. Trash sets it on the trash root and on every descendant that is newly trashed. The stored value is that row's `trashed_at` plus its retention days. Days are resolved with that recording's root as the sweep scope, in this order:

1. the recording's own retention setting, when `config.allow_user_retention_settings = true`
2. the nearest ancestor setting inside that root, including a saved blank value that means keep until manually purged
3. per-recordable capability option such as `purge_after_days: 14`
4. addon-wide `config.default_purge_after_days`

A blank saved setting stores a null `purge_at`. Null is never auto-purged. A nearer setting still wins, so a project setting of 7 days still applies under a workspace that says keep until manually purged.

Restore clears `purge_at` on the rows it restores. A nested trash root stays trashed and keeps its date.

Saving or deleting a retention setting recomputes `purge_at` for trashed rows in that recording's subtree.

Rows trashed before this column existed have a null `purge_at`. The purge leaves them in place until you backfill. After you migrate, and again after you change `default_purge_after_days` or a recordable's `purge_after_days`, run:

```bash
bin/rails recording_studio_trashable:restamp_purge_at
```

`SCOPE_RECORDING_IDS` limits the backfill to those recordings and their descendants. The task is safe to run again.

By default, subtree users cannot override retention through the mounted UI. When
`config.allow_user_retention_settings` is left `false`, saved subtree settings are ignored and
the mounted retention settings page is hidden and redirected away from if visited directly.

Run retention-driven purging explicitly:

```ruby
RecordingStudioTrashable.purge_due_recordings(
  scope_recording: workspace_recording,
  actor: Current.actor,
  metadata: { source: "nightly_retention_job" }
)
```

Or let the addon sweep every root recording for you:

```ruby
RecordingStudioTrashable.purge_due_recordings_for_all_scopes
```

For background or cron-driven purging, the gem now ships with both of these entry points:

- `RecordingStudioTrashable::RetentionPurgeJob.perform_later`
- `bin/rails recording_studio_trashable:purge_due`

Both entry points also support a dry-run mode so operators can preview what would be purged without deleting recordings.

The job and rake task default to sweeping every root recording (`parent_recording_id: nil`).
The sweep reads `purge_at` in one query. It does not load active rows, and it does not resolve days again. Passing scope ids limits which trashed rows are considered. It does not ignore a setting that was above that scope when `purge_at` was stored.
If your app uses `RecordingStudioAccessible`, set `config.retention_purge_actor_resolver`
so scheduled purges run as a real system actor that is allowed to purge.

Example Sidekiq scheduler entry:

```ruby
RecordingStudioTrashable::RetentionPurgeJob.perform_later
RecordingStudioTrashable::RetentionPurgeJob.perform_later(dry_run: true)
```

The retention purger removes due recordings deepest first, then by `trashed_at`. A parent stays skipped while any descendant is still active or not yet due.

Preview the rake task without deleting anything:

```bash
bundle exec rake recording_studio_trashable:purge_due DRY_RUN=true
```

## Internationalization

The gem ships **English only** in `config/locales/en.yml`. Keys nest under `recording_studio.trashable.*`. Lookups go through `Copy.t` / `trashable_t`, which call `RecordingStudio.t`. When a shipped key is missing in the active locale, fallback order is:

1. loaded `:en` (host English overrides included)
2. caller `default:`
3. this gem's `config/locales/en.yml`, registered at boot via `RecordingStudio::Translation.register_shipped_english`

```ruby
Copy.t("trash.title")
Copy.t("flashes.restored", name: page_title)
Copy.t("confirms.purge", name: page_title)
RecordingStudio.t("recording_studio.trashable.trash.title")
```

Only `recording_studio.trashable.*` keys go through `RecordingStudio.t` / `Copy.t`. Host or other-namespace keys (for example Flatpack) stay on `I18n.t` with the same defaults as main. A missing `_html` key with a non-interpolating caller `default:` stays unsafe like view `t`; an interpolating caller `default:` escapes args and returns `html_safe` (stricter than view `t`). A plain `default:` with no interpolation is returned as a plain (non-`html_safe`) String, so views will escape it.

Hosts own other languages. Copy `recording_studio.trashable.*` into `config/locales/<locale>.yml` and list that locale in `config.i18n.available_locales`. Do not add `RecordingStudio_Internationalization` as a dependency of this gem — it is optional on the host (the dummy uses it to switch English/French). Hosts override by defining the same nested keys in their own `config/locales`.

Helper arguments and host translations still win. `Copy.value` and `Copy.defaulted` keep an explicit string when the host passed one, and follow the locale when the host left the English default. Do not hand-copy English `default:` strings that match `en.yml`. Requires Recording Studio `>= 7.0`, `< 8.0`.


Stored names stay data: recording titles, type names, and other database content are not translated.

The engine has no layout file of its own. `RecordingStudioTrashable::ApplicationController` calls `recording_studio_layout { RecordingStudioTrashable.configuration.layout }`. A `nil` setting follows `RecordingStudio.configuration.layout`, then `"recording_studio/default_layout"`. `false` skips the layout. A callable must accept `controller:` and return a String, `nil`, or `false`. Views set `content_for :title` and `:subtitle`, call `flat_pack_page_nav` for back and close, and `register_page_nav` for page actions. Hosts that replace the default layout should set `<html lang>` (the dummy layout does this, plus `dir` when Internationalization is loaded).

The engine overview page (`/recording_studio_trashable`) follows the locale under `recording_studio.trashable.home.*`. Authorization action labels on that page use `Copy.action_name` (`recording_studio.trashable.actions.*`). Method names shown as code on that page, Metrics DSL titles (captured at registration), generator CLI text, unknown-filter `ArgumentError`s, and other developer errors stay English.

Add [Recording Studio Internationalization](https://github.com/bowerbird-app/RecordingStudio_Internationalization) on the host when you want a language selector.

## Dummy app showcase

Dummy credentials (`test/dummy/config/credentials.yml.enc`) are encrypted with the shared RecordingStudio_* development master key. Set `RAILS_MASTER_KEY` or put that key in `test/dummy/config/master.key` (gitignored). Keep the encrypted file; do not generate a per-repo dummy key.

The dummy app demonstrates:

- `Workspace` as the root recordable
- `Project`, `Page`, and `Folder` recordables
- `Page` as trashable and `Folder` as non-trashable
- workspace and project scoped trash bins
- Recording Studio API in development/test (`/recording_studio_api`) for trash capability actions
- trash, restore, purge, and retention settings flows
- Recording Studio core default layout (back/close page nav, one page title) for dummy and mounted screens
- docs pages for Setup, Configuration, Adding to a recordable, and Methods, linked from the home hub
- English and French, switched with Recording Studio Internationalization (dummy only). The dummy top nav has no language selector. Tests post `{ locale: "fr" }` to the Internationalization locale endpoint. French keys live in `test/dummy/config/locales/fr.yml`. The engine does not ship French.
- Dummy Tailwind scans installed Flatpack components (including `/usr/local/lib/ruby/gems`) so Flatpack utilities compile. Run `bin/rails tailwindcss:build` from `test/dummy` after gem updates.

## Core follow-up assumptions

Recording Studio 6.1 requires every configured recordable type to declare `recording_studio_recordable(...)`. Root creation must use root-declared recordables, and child recordings must be created under an allowed parent recording. Create a missing root with `RecordingStudio.create_root_recording!`. `root_recording_for` only finds one. This gem requires RecordingStudio `>= 7.0`, `< 8.0` (development pin tag `v7.8.0`) and Flatpack `>= 0.1.315` (development pin tag `v0.2.0`). Recording Studio 6.9.0 and later write `root_recording_id` on events, so copy core migration `20261114090000_add_root_recording_id_to_recording_studio_events` into the host before using those releases. The dummy app includes that copy. Hosts moving to Recording Studio 7.7 must run the Recording Studio 7.4, 7.5, and 7.7 migrations. The dummy app does not copy those three. Host opt-in is `include RecordingStudio::Capabilities::Trashable.to(**opts)`, a thin wrapper around `RecordingStudio::Capabilities.include_for(:trashable, **options)`. Installing this gem does not enable trash on any recordable type. Do not include `RecordingStudio::UsesDefaultLayout` or hard-code `layout "recording_studio/default_layout"`. Set `config.layout` instead.

This addon:

- keeps public trash APIs addon-owned and namespaced
- owns its trash schema through addon migrations
- avoids relying on RecordingStudio core's default trash behavior or exposing new default scopes
- registers the `trashable` capability with `source: "recording_studio_trashable"` and no capability-owned `child_recordables`

## Validation

From the repository root:

```bash
bundle exec rake test
```

If dummy app boot, routes, assets, or migrations change, also validate the dummy app:

```bash
cd test/dummy
bundle install
bin/rails db:setup
BUNDLE_GEMFILE=$PWD/Gemfile RAILS_ENV=test bundle exec ruby -e 'require_relative "config/environment"; puts Rails.application.class.name'
bin/dev
```

The `ruby -e` check confirms the dummy app boots in the test environment without needing to keep a server running.

Then open the dummy app locally and verify the mounted surfaces still load:

- `/`
- `/recording_studio`
- `/recording_studio_trashable`
- `/recording_studio_trashable/recordings/:recording_id/trash_bin`
- `/showcase/setup`

## Cloud Agent boot

Cloud Agent Builds run `.cursor/install.sh`, then `.cursor/fetch-skills.sh`.
The install hook provisions a cold image. On a warm snapshot it skips apt,
ruby-build, db:prepare, and tailwind when Ruby, bundle, and Postgres are
already usable. If `RAILS_MASTER_KEY` is set, it writes gitignored
`test/dummy/config/master.key` so dummy credentials decrypt. Fetch-skills
always runs last. `.cursor/start.sh` starts PostgreSQL on each boot. Rebuild
with Draft off to load a new pack. See
[Cursor skills in Cloud Agents](docs/cursor-skills.md).

## Operations API metrics

Trashable registers a site-wide `:trash` resource with RecordingStudioMetrics.
The engine calls `RecordingStudioTrashable::Metrics.register!` on reload. That
method calls `RecordingStudioMetrics.register` with
`api_authorize` as `RecordingStudioTrashable::Api::Access.can_view?`
(AdminRoot `:view` through RecordingStudioAccessible).

This gem does not call `RecordingStudioMetrics::Api.register!`. The host
registers Metrics endpoints once:

```ruby
RecordingStudioMetrics::Api.register!(api: :operations)
```

| Identifier | MCP tool | Meaning |
| --- | --- | --- |
| `trash.in_trash` | `trash-in_trash` | Count of `RecordingStudio::Recording` rows with `trashed_at` set |
| `trash.in_trash_by_type` | `trash-in_trash_by_type` | That same current trash, grouped by `recordable_type` |
| `trash.trashed_over_time` | `trash-trashed_over_time` | Current trash bucketed by `trashed_at` |

RecordingStudio MCP 0.17.0 makes one catalog tool per metric. The tool name is
the identifier with its first dot replaced by a hyphen. `from`, `to`, and
`interval` are arguments on `trash.trashed_over_time` only. Count and breakdown
tools do not take a time window.

Purged items are deleted, so these are current-trash totals and
trashed-over-time of still-existing items only. There is no extra event log.

Add `recording_studio_metrics` at tag `v0.10.0` (`>= 0.3.0, < 1.0`).
