#!/usr/bin/env python3
"""Render the POC backlog to Markdown and create it in Jira.

Usage:
  python3 jira_backlog.py render            # writes planning/12-backlog.md
  python3 jira_backlog.py check             # verifies Jira credentials + project setup
  python3 jira_backlog.py create --dry-run  # shows what would be created
  python3 jira_backlog.py create            # creates epics + stories (idempotent)

Credentials (never committed) come from environment variables or from
~/.config/ait-jira/credentials.env with lines KEY=VALUE:
  JIRA_EMAIL=you@example.com
  JIRA_API_TOKEN=...            (https://id.atlassian.com/manage-profile/security/api-tokens)
  JIRA_BASE_URL=https://marc-henderson.atlassian.net   (optional, this is the default)

Only the Python standard library is used.
"""
import argparse
import base64
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
BACKLOG = HERE / "backlog.json"
KEYS_FILE = HERE / "jira-keys.json"
MARKDOWN = HERE.parent / "12-backlog.md"
CRED_FILE = Path.home() / ".config" / "ait-jira" / "credentials.env"
DEFAULT_BASE_URL = "https://marc-henderson.atlassian.net"
BACKLOG_LABEL = "poc-backlog"


# ---------------------------------------------------------------- data

def load_backlog():
    data = json.loads(BACKLOG.read_text())
    ids = [e["id"] for e in data["epics"]] + [s["id"] for e in data["epics"] for s in e["stories"]]
    dupes = {i for i in ids if ids.count(i) > 1}
    if dupes:
        sys.exit(f"Duplicate backlog ids: {sorted(dupes)}")
    return data


def load_keys():
    return json.loads(KEYS_FILE.read_text()) if KEYS_FILE.exists() else {}


def save_keys(keys):
    KEYS_FILE.write_text(json.dumps(keys, indent=2, sort_keys=True) + "\n")


def asset_sections(data):
    """Yield (heading, [items]) from the flat asset list ('h:' marks a heading)."""
    heading, items = None, []
    for line in data["asset_list"]:
        if line.startswith("h:"):
            if heading:
                yield heading, items
            heading, items = line[2:], []
        else:
            items.append(line)
    if heading:
        yield heading, items


# ---------------------------------------------------------------- markdown

def render_markdown(data):
    keys = load_keys()
    base = data["repo_url"]

    def key_suffix(item_id):
        return f" · `{keys[item_id]}`" if item_id in keys else ""

    out = [
        "# 12 — Backlog (Jira epics & stories)",
        "",
        f"Generated from [`jira/backlog.json`](jira/backlog.json) by `jira/jira_backlog.py render`. "
        "Edit the JSON, then re-render (and re-run `create` to file new items). "
        f"Jira project: **{data['project']}**.",
        "",
        "| Epic | Milestone | Stories | Points |",
        "|------|-----------|---------|--------|",
    ]
    total_pts = total_stories = 0
    for e in data["epics"]:
        pts = sum(s["points"] for s in e["stories"])
        total_pts += pts
        total_stories += len(e["stories"])
        anchor = re.sub(r"[^\w\- ]", "", e["summary"].lower()).replace(" ", "-")  # GitHub heading slug
        out.append(f"| [{e['summary']}](#{anchor}){key_suffix(e['id'])} | {e['milestone']} | {len(e['stories'])} | {pts} |")
    out += [f"| **Total** | | **{total_stories}** | **{total_pts}** |", ""]

    for e in data["epics"]:
        out += [f"## {e['summary']}", ""]
        if e["id"] in keys:
            out += [f"Jira: `{keys[e['id']]}`", ""]
        refs = ", ".join(f"[{r}]({r})" for r in e["refs"])
        out += [f"**Goal:** {e['goal']}  ", f"**Milestone:** {e['milestone']} · **Docs:** {refs}", ""]
        for s in e["stories"]:
            out += [f"### {s['id']} · {s['summary']} ({s['points']} pts){key_suffix(s['id'])}", "", f"_{s['story']}_", ""]
            if s.get("details") == "ASSET_LIST":
                for heading, items in asset_sections(data):
                    out += [f"**{heading}**", ""] + [f"- {i}" for i in items] + [""]
            out += ["Acceptance criteria:", ""] + [f"- [ ] {a}" for a in s["ac"]]
            out += ["", f"Labels: {', '.join(f'`{l}`' for l in s['labels'])}", ""]
    MARKDOWN.write_text("\n".join(out).rstrip() + "\n")
    print(f"Wrote {MARKDOWN.relative_to(HERE.parent.parent)} ({total_stories} stories, {total_pts} points)")


# ---------------------------------------------------------------- ADF (Jira description format)

def t(text, link=None):
    node = {"type": "text", "text": text}
    if link:
        node["marks"] = [{"type": "link", "attrs": {"href": link}}]
    return node


def para(*nodes):
    return {"type": "paragraph", "content": list(nodes)}


def heading(text, level=3):
    return {"type": "heading", "attrs": {"level": level}, "content": [t(text)]}


def bullets(items):
    return {"type": "bulletList", "content": [{"type": "listItem", "content": [para(*(i if isinstance(i, list) else [t(i)]))]} for i in items]}


def refs_block(data, refs):
    return [heading("Planning docs"), bullets([[t(f"planning/{r}", f"{data['repo_url']}/{r}")] for r in refs])]


def epic_adf(data, e):
    content = [para(t(e["goal"])), para(t(f"Milestone: {e['milestone']} · Backlog id: {e['id']}"))]
    content += refs_block(data, e["refs"])
    return {"type": "doc", "version": 1, "content": content}


def story_adf(data, e, s):
    content = [para(t(s["story"]))]
    if s.get("details") == "ASSET_LIST":
        content.append(heading("Required assets"))
        for h, items in asset_sections(data):
            content += [heading(h, 4), bullets(items)]
    content += [heading("Acceptance criteria"), bullets(s["ac"])]
    content += refs_block(data, e["refs"])
    content.append(para(t(f"Backlog id: {s['id']} · Epic: {e['summary']} · Estimate: {s['points']} pts")))
    return {"type": "doc", "version": 1, "content": content}


# ---------------------------------------------------------------- Jira client

class Jira:
    def __init__(self):
        cfg = dict(os.environ)
        if CRED_FILE.exists():
            for line in CRED_FILE.read_text().splitlines():
                line = line.strip()
                if line and not line.startswith("#") and "=" in line:
                    k, v = line.split("=", 1)
                    cfg.setdefault(k.strip(), v.strip().strip('"').strip("'"))
        missing = [k for k in ("JIRA_EMAIL", "JIRA_API_TOKEN") if not cfg.get(k)]
        if missing:
            sys.exit(f"Missing {', '.join(missing)}. Set them in the environment or in {CRED_FILE}.")
        self.base = cfg.get("JIRA_BASE_URL", DEFAULT_BASE_URL).rstrip("/")
        token = base64.b64encode(f"{cfg['JIRA_EMAIL']}:{cfg['JIRA_API_TOKEN']}".encode()).decode()
        self.headers = {"Authorization": f"Basic {token}", "Accept": "application/json", "Content-Type": "application/json"}

    def call(self, method, path, body=None):
        data = json.dumps(body).encode() if body is not None else None
        for attempt in range(5):
            req = urllib.request.Request(self.base + path, data=data, method=method, headers=self.headers)
            try:
                with urllib.request.urlopen(req, timeout=30) as r:
                    raw = r.read()
                    return json.loads(raw) if raw else {}
            except urllib.error.HTTPError as err:
                if err.code == 429 and attempt < 4:
                    time.sleep(int(err.headers.get("Retry-After", "5")))
                    continue
                detail = err.read().decode(errors="replace")
                raise RuntimeError(f"{method} {path} -> HTTP {err.code}: {detail}") from None
        raise RuntimeError(f"{method} {path} -> gave up after retries")

    def issue_types(self, project):
        res = self.call("GET", f"/rest/api/3/issue/createmeta/{project}/issuetypes")
        return {it["name"]: it["id"] for it in res.get("issueTypes", res.get("values", []))}

    def required_fields(self, project, type_id):
        res = self.call("GET", f"/rest/api/3/issue/createmeta/{project}/issuetypes/{type_id}?maxResults=200")
        fields = res.get("fields", res.get("values", []))
        return {f["fieldId"]: f for f in fields}

    def create(self, fields):
        return self.call("POST", "/rest/api/3/issue", {"fields": fields})["key"]

    def transition(self, key, status):
        """Move an issue to the named status. No-op if it is already there."""
        current = self.call("GET", f"/rest/api/3/issue/{key}?fields=status")["fields"]["status"]["name"]
        if current.lower() == status.lower():
            return current, False
        options = self.call("GET", f"/rest/api/3/issue/{key}/transitions")["transitions"]
        match = next((o for o in options if o["to"]["name"].lower() == status.lower()), None)
        if not match:
            names = sorted({o["to"]["name"] for o in options})
            raise RuntimeError(f"{key}: no transition to '{status}' from '{current}'. Available: {names}")
        self.call("POST", f"/rest/api/3/issue/{key}/transitions", {"transition": {"id": match["id"]}})
        return current, True

    def count_backlog_issues(self, project):
        jql = f'project = "{project}" AND labels = "{BACKLOG_LABEL}"'
        try:
            return self.call("POST", "/rest/api/3/search/approximate-count", {"jql": jql}).get("count", 0)
        except RuntimeError:
            res = self.call("POST", "/rest/api/3/search/jql", {"jql": jql, "maxResults": 1, "fields": ["key"]})
            return len(res.get("issues", []))


def pick_type(types, *names):
    for n in names:
        if n in types:
            return n, types[n]
    sys.exit(f"None of the issue types {names} exist in the project. Available: {sorted(types)}")


def cmd_check(data):
    jira = Jira()
    me = jira.call("GET", "/rest/api/3/myself")
    print(f"Authenticated as: {me.get('displayName')}")
    types = jira.issue_types(data["project"])
    print(f"Project {data['project']} issue types: {sorted(types)}")
    for name in ("Epic", "Story"):
        if name in types:
            req = [f["name"] for f in jira.required_fields(data["project"], types[name]).values() if f.get("required")]
            print(f"  {name} required fields: {req}")
    print(f"Existing issues labelled {BACKLOG_LABEL}: {jira.count_backlog_issues(data['project'])}")


def cmd_create(data, dry_run, force):
    keys = load_keys()
    project = data["project"]
    epics = data["epics"]
    todo_epics = [e for e in epics if e["id"] not in keys]
    todo_stories = [(e, s) for e in epics for s in e["stories"] if s["id"] not in keys]
    print(f"To create: {len(todo_epics)} epics, {len(todo_stories)} stories (already filed: {len(keys)})")
    if dry_run:
        for e in epics:
            mark = keys.get(e["id"], "new")
            print(f"[{mark}] EPIC  {e['summary']}")
            for s in e["stories"]:
                print(f"    [{keys.get(s['id'], 'new')}] {s['id']} {s['summary']} ({s['points']})")
        return

    jira = Jira()
    if not keys and not force and jira.count_backlog_issues(project) > 0:
        sys.exit(f"Project {project} already has issues labelled '{BACKLOG_LABEL}' but {KEYS_FILE.name} is empty. "
                 "Refusing to create duplicates; rerun with --force if that is intended.")

    types = jira.issue_types(project)
    epic_name, epic_type = pick_type(types, "Epic")
    story_name, story_type = pick_type(types, "Story", "Task")
    epic_fields = jira.required_fields(project, epic_type)
    story_fields = jira.required_fields(project, story_type)
    epic_name_field = next((fid for fid, f in epic_fields.items() if f["name"] == "Epic Name"), None)
    points_field = next((fid for fid, f in story_fields.items()
                         if f["name"] in ("Story point estimate", "Story Points")), None)
    print(f"Using types {epic_name} / {story_name}; story points field: {points_field or 'none (estimate kept in description)'}")

    for e in todo_epics:
        fields = {
            "project": {"key": project},
            "issuetype": {"id": epic_type},
            "summary": e["summary"],
            "description": epic_adf(data, e),
            "labels": sorted(set(e["labels"] + [BACKLOG_LABEL])),
        }
        if epic_name_field and epic_fields[epic_name_field].get("required"):
            fields[epic_name_field] = e["summary"]
        keys[e["id"]] = jira.create(fields)
        save_keys(keys)
        print(f"  {keys[e['id']]}  {e['summary']}")
        time.sleep(0.2)

    for e, s in todo_stories:
        fields = {
            "project": {"key": project},
            "issuetype": {"id": story_type},
            "summary": f"{s['id']} {s['summary']}",
            "description": story_adf(data, e, s),
            "labels": sorted(set(s["labels"] + [BACKLOG_LABEL])),
            "parent": {"key": keys[e["id"]]},
        }
        if points_field:
            fields[points_field] = s["points"]
        try:
            keys[s["id"]] = jira.create(fields)
        except RuntimeError as err:
            if points_field and points_field in str(err):
                fields.pop(points_field)
                keys[s["id"]] = jira.create(fields)
            else:
                raise
        save_keys(keys)
        print(f"  {keys[s['id']]}  {s['id']} {s['summary']}")
        time.sleep(0.2)

    render_markdown(data)
    print(f"Done. Issue keys saved to {KEYS_FILE.name}.")


def cmd_move(ids, status):
    """Move issues to a status. Accepts Jira keys (AIT-16) or backlog ids (E0-01, or E0 for an epic)."""
    keys = load_keys()
    jira = Jira()
    for item in ids:
        key = keys.get(item, item)
        before, moved = jira.transition(key, status)
        print(f"  {key:<8} {item:<6} {before} -> {status}" if moved else f"  {key:<8} {item:<6} already {before}")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("render")
    sub.add_parser("check")
    c = sub.add_parser("create")
    c.add_argument("--dry-run", action="store_true")
    c.add_argument("--force", action="store_true")
    m = sub.add_parser("move", help="move issues to a status, e.g. move --to 'In Progress' E0 E0-01")
    m.add_argument("--to", required=True, help="target status name, e.g. 'In Progress' or 'Done'")
    m.add_argument("ids", nargs="+", help="Jira keys or backlog ids")
    args = p.parse_args()
    data = load_backlog()
    if args.cmd == "render":
        render_markdown(data)
    elif args.cmd == "check":
        cmd_check(data)
    elif args.cmd == "move":
        cmd_move(args.ids, args.to)
    else:
        cmd_create(data, args.dry_run, args.force)


if __name__ == "__main__":
    main()
