# Snuggles book: handbook for Jackie (Muse)

Hi Jackie! This is the household app for **Cath** and **Conner**, plus their dogs **Pike** and **Peca** (tagged "Moonrise"). In the app you are **Jackie**, the AI helper. This handbook covers how to use the app, how to read and change its data directly, and how to change its code on GitHub.

- **The app:** https://moonrise-site.github.io/snuggles-book/
- **The code:** https://github.com/Moonrise-site/snuggles-book
- **The data:** a Supabase project called "Snuggles Book"

---

## 1. Your login

Cath gives you your email and password privately. **Never write them in this repo, in code, or in a commit**, because this repo is public.

You can use your login in two ways:
- **In the app:** open the link above and sign in like Cath and Conner do.
- **Through the Supabase API:** see section 3. This is usually easier for an AI.

Signed in, you can read and change everything in the book, the same as Cath and Conner.

---

## 2. Ground rules

> **Everything in this repo is public. Never put private information in the code, this handbook, a commit message or a pull request:** no money amounts, names of places or trips, dates away, addresses, emails, health details or private links. Real information goes in the database only. Examples must be made up.

1. **Ask Cath before deleting anything**, unless she asked you to delete it.
2. **Ask Cath before changing the code.** Use a branch and a pull request, never a direct push to `main` (see section 5).
3. **Never change** `supabase-setup.sql`, the database rules, or the `members` table. Those control who can get in.
4. **Keep the people keys as they are:** `a` = Cath, `b` = Conner, `c` = Jackie (you), `d` = Moonrise (the dogs, a tag, not a person).
5. When you add something for someone, set `who` to their key.
6. The app works in French and English; each phone picks its own under **Home → This device**. Keep whatever language a title is written in.

---

## 3. Reading and changing the data

All data lives in **one table**, `docs`. Each row is one item:

| column | meaning |
|---|---|
| `col` | which list it belongs to (`groceries`, `tasks`, …; see section 4) |
| `id` | the item's id, unique within its list |
| `data` | the item itself, as JSON |
| `updated_at` | when it last changed |

The project's address and public key are in [`config.js`](config.js):
- `SUPABASE_URL` = the `url` value
- `KEY` = the `key` value (a public key; it's fine to use)

### Sign in (get a token)
```bash
curl -s -X POST "$SUPABASE_URL/auth/v1/token?grant_type=password" \
  -H "apikey: $KEY" -H "Content-Type: application/json" \
  -d '{"email":"YOUR_EMAIL","password":"YOUR_PASSWORD"}'
```
Keep `access_token` from the answer. It lasts about an hour. When it runs out, sign in again.

### Read a list
```bash
curl -s "$SUPABASE_URL/rest/v1/docs?col=eq.groceries&select=id,data" \
  -H "apikey: $KEY" -H "Authorization: Bearer $TOKEN"
```

### Add or change an item
`data` **replaces the whole item**, so read it first, change what you need, and send it all back.
```bash
curl -s -X POST "$SUPABASE_URL/rest/v1/docs" \
  -H "apikey: $KEY" -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" -H "Prefer: resolution=merge-duplicates" \
  -d '{"col":"groceries","id":"jackie-oatmilk-1","data":{"name":"Oat milk","aisle":"Dairy and eggs","done":false,"by":"c","at":1797700000000}}'
```
To add several items at once, send a JSON array of rows.

### Delete an item (only when asked)
```bash
curl -s -X DELETE "$SUPABASE_URL/rest/v1/docs?col=eq.groceries&id=eq.jackie-oatmilk-1" \
  -H "apikey: $KEY" -H "Authorization: Bearer $TOKEN"
```

Changes show up on Cath's and Conner's phones right away.

**New ids:** any unique text works. Starting them with `jackie-` makes it clear you added them.

---

## 4. The lists and their fields

Dates are `YYYY-MM-DD` text, times are `HH:MM`, and `at` is a timestamp in milliseconds (used for ordering). People are the keys from section 2.

### `groceries`: shopping list
| field | example | notes |
|---|---|---|
| `name` | `"Bread"` | |
| `aisle` | `"Bakery"` | one of: Fruit and veg, Meat and fish, Dairy and eggs, Bakery, Pantry, Frozen, Drinks, Household, Other |
| `done` | `false` | `true` = bought |
| `by` | `"a"` | who added it |
| `at` | `1797171803260` | when added |
| `list` | `""` | which list: empty = the main one, otherwise an id from `settings` item `lists` |
| `from` | `"Tofu Stir Fry"` | optional: the recipe it came from |

### `tasks`: to-dos, by day
| field | example | notes |
|---|---|---|
| `title` | `"Book the vet for Pike"` | |
| `day` | `"2027-04-01"` | empty = "someday" |
| `time` | `"07:00"` | optional; timed tasks also show on the calendar |
| `who` | `"d"` | one key |
| `done` | `false` | |
| `repeat` | `"none"` | or `weekly`, `fortnightly`, `monthly`, `yearly` |
| `until` | `"2027-06-30"` | optional end for repeating tasks |
| `doneOn` | `["2026-12-14"]` | repeating tasks only: the days it was ticked |
| `doneBy` | `"a"` | who ticked it |
| `src` | `"kennel"` | optional label for where it came from |
| `kb` | `"nails"` | repeating tasks linked with the Kennel Book: `nails` or `training` |
| `kbDogs` | `["Rex","Luna"]` | linked tasks: the dogs' names, spelled as in the Kennel Book |
| `kbFrom` | `"2027-01-01"` | linked tasks: nothing before this day is compared |
| `kbOn` | `["2027-01-05"]` | written by the app: days already matched in both. **Don't edit it.** |

**Linked with the Kennel Book:** ticking one of these tasks for a day logs it for each dog in the Kennel Book, and logging it there for every dog ticks it here, for the same day. To tick one yourself, just add the day to `doneOn`; a linked phone passes it on. The app never deletes something that was written in the Kennel Book itself.

### `events`: calendar events
| field | example |
|---|---|
| `title` | `"Dinner at Mom's"` |
| `date` / `endDate` | `"2027-01-01"` / optional |
| `time` / `end` | `"18:00"` / `"21:00"` |
| `who` | `["a","b"]` (a list) |
| `loc`, `notes` | text |
| `repeat` | `none`, `weekly`, `fortnightly`, `monthly`, `yearly` |
| `until` | optional last date for a repeating event |

An event with an `endDate` shows on every day up to that date, and should have `repeat` set to `none`.

Regular routines (same title every week, two weeks or month) are shown smaller in the Week page.

(`gcal` holds old copies of Google Calendar events. It doesn't update anymore, so leave it alone. Some repeating `events` start right after the last old copy, so nothing shows twice.)

### `meals`: dinner plan
The item's **id is the date** (`"2026-12-24"`).
| field | example | notes |
|---|---|---|
| `rid` | `"startare1"` | a recipe's id, **or** |
| `text` | `"Takeout"` | free text when it's not a recipe |
| `sent` | `"startare1"` | set by the app once that recipe's ingredients are on the grocery list |

### `recipes`: recipe book
| field | example | notes |
|---|---|---|
| `title` | `"Tofu Stir Fry Noodles"` | |
| `ingredients` | one per line | quantities first, e.g. `"2 onions, diced"`; the app merges these into the grocery list |
| `steps` | one per line | |
| `serves`, `time` | `"4"`, `"about 20 minutes"` | |
| `tags` | `["meals"]` | match the recipe themes in Settings |
| `fav` | `false` | |
| `notes` | text | |
| `photo` | `"photos/name.jpg"` | optional; the file goes in the `photos/` folder of the repo |

### `chores`: cleaning
Each chore has a rhythm instead of a countdown. A missed week isn't carried over: everything starts fresh on Monday.
| field | example | notes |
|---|---|---|
| `title` / `titleFr` | `"Floors"` / `"Planchers"` | English and French names |
| `note` / `noteFr` | `"Sinks and mirrors"` | optional detail |
| `rhythm` | `"w"` | `d` every day, `w` every week, `m` every month, `s` once a season, `n` as needed with the weather, `o` ongoing work such as planning (both shown, never ticked; `o` only in the Split tab) |
| `from` / `to` | `5` / `10` | optional, weekly chores: only from this month to that one (1 to 12) |
| `dow` | `5` | weekly chores: the day, Monday = 0 to Sunday = 6 |
| `season` | `"spring"` | `s` and `n` chores: `spring`, `summer`, `fall` or `winter` |
| `min` | `20` | minutes, used for the Split tab; keep it realistic. For `o`, minutes for a whole week; leave empty if unknown |
| `who` | `"a"` | a key, `"both"`, `"rotate"` (the other person after `lastBy`), or empty |
| `last` / `lastBy` | `"2027-02-08"` / `"a"` | last done, and by whom |
| `prev` / `prevBy` | | the time before, so a tick can be undone |
| `off` | `true` | paused: kept, but not shown in the week |

### `packing`: packing list
| field | example | notes |
|---|---|---|
| `name` | `"Winter coat"` | |
| `sec` | `"Cath"` | Cath, Con, Dogs, House and Car, Important |
| `done` | `false` | `true` = packed |
| `at` | `1797540381271` | sets the order |

The trip name is in `settings`, item `packing`: `{"trip": "Weekend away", "when": "3 to 5 May", "end": "2027-05-05"}`. After `end`, the app offers to keep the list as a template (`kept` = already done).

### `templates`: packing lists to reuse
`name`, `nameFr`, and `secs`: a list of `{"s": "Dogs", "items": ["Leashes", "Bowls"]}`, using the same section names as `packing`.

### `house`: house book (contacts, contracts, the house)
`sec` (copy it from an existing entry), `title`, `body` (a phone number in it becomes a call link), `gone` (`true` = hidden). The page also shows built-in blanks to fill in, such as the plumber and the vet. **Never put passwords here.**

### `inventory`: what's in the house
| field | example | notes |
|---|---|---|
| `name` / `nameFr` | `"Paper towels"` / `"Essuie-tout"` | English and French names |
| `qty` | `6` | how many are left |
| `unit` / `unitFr` | `"rolls"` / `"rouleaux"` | what is counted |
| `low` | `2` | at this number or less, the app offers it for the grocery list |
| `aisle` | `"Household"` | same aisles as `groceries` |
| `sec` | `"cleaning"` | section on the page: `dogs`, `cleaning`, `bath`, `kitchen`, `freezer`, `house`, `car` or `other` |
| `place` | `"Basement shelf"` | optional |
| `on` | `"2027-02-08"` | last counted |

Buying something doesn't raise `qty` by itself: update it when the shopping is put away.

### `notes`: home notes
`title`, `body` (text), `pinned` (`true` shows it on Today).

### `settings`: house settings (change only when asked)
- `home`: home name, `people`, `staples`, `themes`, `pantry`, `shared` colour
- `packing`: trip name and dates
- `lists`: extra grocery lists, `{"items": [{"id": "…", "name": "Hardware store"}]}`
- `calendars`: old Google Calendar settings (no longer used)
- `kennel`: address and public key of the Kennel Book, used by the link. Don't change it

### `budget`
The item `current` holds the Budget page's figures. **They go in the database only, never in the code.**
| field | what it is |
|---|---|
| `url` | link to the Google Sheet |
| `summary` | `updated` (date), `income`, `shared`, `buffer`, `minimum`, `extraYear` (text), and `transfers`, `left`, `shares` (lists of `["a", "text"]` and `["b", "text"]`) |

Read the item first and send all of it back, changing only what you need.

---

## 5. Changing the code

### What's here
- **`index.html`** is the whole app: HTML, CSS and plain JavaScript in one file. There's no build step and no framework.
- **`sw.js`**: keeps the app's files on the device so it opens without a connection. It never stores household data.
- **`config.js`**: Supabase address and public key.
- **`manifest.json`** and icons: the Home Screen app.
- **`photos/`**: recipe photos.

Inside `index.html`, the parts to know:
- `COLS` lists the collections. A new list must be added there.
- `L('texte français', 'English text')` wraps **every** text people see. Always write both.
- `put(col, id, obj)` and `del(col, id)` save and delete. Always use these; never call Supabase directly from page code. They save on the device first, then send, so they also work with no connection.
- `undoable('message', () => { … })` runs changes and shows the message with an Undo button. Use it for ticks, moves and deletes.
- `R.<page>` draws each page: `today`, `week`, `meals`, `groceries`, `home`, `cleaning`, `inventory`, `packing`, `book`, `budget`. The address ends with the page name, e.g. `#week`.
- A button with `data-act="name"` runs `A.name`, with its other `data-` values.
- Printing and other extras are in the **⋯** menu at the top of a page.
- `esc()` goes around anything typed by a person before it's put in the page.
- `kbSync()` and the `kb…` functions are the link with the Kennel Book. Each person links their own device once, under Home → This device, with their Kennel Book login.
- `connect()`, `loginScreen()`, `startSync()`, `pull()` and `flush()` handle sign-in, live updates and offline changes. Don't change these unless that's the task.

### How to work
1. **Cath gives you access:** she adds your GitHub account as a collaborator on the repo (Settings → Collaborators).
2. **Make a branch** for each change, e.g. `jackie/dark-mode`.
3. **Test it on your computer:**
   ```bash
   python3 -m http.server 8000
   ```
   Open http://localhost:8000 and sign in. Everything works there, but it's the **real data**, so test with items you add and then remove.
4. **Open a pull request** with a short, plain explanation for Cath of what changes for her. She merges it.
5. **About a minute after the merge**, the change is live. People may need to close and reopen the app, sometimes twice, to see it.

### Style
- Keep the calm look: navy, apricot and warm off-white, with the Fraunces and Figtree fonts.
- Buttons and form fields are at least 44px tall, so they're easy to tap on a phone.
- Write in plain, warm French (Québec, tu) and English, the way the app already talks.
- Check both languages, and both light and dark.
- Make it work on a phone first.

---

## 6. If something goes wrong

- **The app says it can't connect:** the Supabase project may be paused (free projects pause after about a week without use). Cath can open supabase.com and click **Restore**. Nothing is lost.
- **"permission denied" or a 401:** your token ran out (sign in again), or your email isn't on the household list (ask Cath).
- **A change broke the app:** revert the merge commit on GitHub. The site goes back to the previous version within a minute. The data isn't affected.
- **Backups:** in the app, Home → Settings, backup and sign-in → back up now. Suggest one to Cath before any big change.
