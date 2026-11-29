#!/usr/bin/env python3
"""Printables.com GraphQL API client, model searcher, 3MF downloader, and 3MF-to-OpenSCAD reverse-engineering utility.

Supports all public Printables GraphQL operations (https://api.printables.com/graphql/):
  - search       : QuickSearch (quickSearchPrints) + full SearchModels (searchPrints2)
  - list         : Browse trending/latest/popular models via ModelList (morePrints) & ModelListCount
  - inspect      : ModelDetail + ModelFiles (.3mf/.stl/.step/.gcode inventory) + RelatedModels
  - download     : Resolve signed download links via GetDownloadLink and download .3mf/.stl files
  - analyze-3mf  : Inspect local or remote Printables .3mf files to extract exact dimensions,
                   socket/bore tolerances, 0.60 mm flush multi-color inlays, custom supports,
                   and emit parametric OpenSCAD (.scad) reference code
  - metadata     : Query Categories, Materials, Printers, Licenses, ModelingApps, or OpenContests
"""

from __future__ import annotations

import argparse
import fnmatch
import json
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any, Sequence

sys.path.insert(0, str(Path(__file__).resolve().parent))
from scad_utils import (  # noqa: E402
    inspect_3mf_package,
)

PRINTABLES_GRAPHQL_URL = "https://api.printables.com/graphql/"
DEFAULT_CLIENT_UID = "e00b2130-e3aa-4841-8443-94d0f4481916"
DEFAULT_CLIENT_VERSION = "v4.14.3"
DEFAULT_USER_AGENT = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) "
    "AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
)


# ------------------------------------------------------------------------------
# GraphQL Queries & Fragments (Sourced from Printables GraphQL API v4.14.3)
# ------------------------------------------------------------------------------

GQL_QUICK_SEARCH = """
query QuickSearch($query: String!, $apps: Boolean = false) {
  apps(query: $query, limit: 3) @include(if: $apps) {
    items {
      id
      name
      slug
      nsfw
      image {
        filePath
        rotation
        __typename
      }
      __typename
    }
    __typename
  }
  appsCount(query: $query) @include(if: $apps)
  allModels: quickSearchPrints(query: $query, printType: print, paid: all) {
    totalCount
    clickToken
    items {
      ...ModelQuickSearch
      __typename
    }
    __typename
  }
  models: quickSearchPrints(query: $query, printType: print) {
    totalCount
    clickToken
    items {
      ...ModelQuickSearch
      __typename
    }
    __typename
  }
  store: quickSearchPrints(query: $query, printType: print, paid: paid) {
    totalCount
    clickToken
    items {
      ...ModelQuickSearch
      __typename
    }
    __typename
  }
  eduProjects: quickSearchPrints(query: $query, printType: edu_project) {
    totalCount
    clickToken
    items {
      ...ModelQuickSearch
      eduProject {
        id
        __typename
      }
      __typename
    }
    __typename
  }
  collections: quickSearchCollections(query: $query) {
    totalCount
    items {
      id
      name
      user {
        id
        handle
        __typename
      }
      __typename
    }
    __typename
  }
  users: quickSearchUsers(query: $query) {
    totalCount
    items {
      id
      publicUsername
      handle
      verified
      __typename
    }
    __typename
  }
}
fragment ModelQuickSearch on QuickSearchPrintType {
  id
  name
  slug
  image {
    filePath
    rotation
    __typename
  }
  nsfw
  __typename
}
""".strip()

GQL_SEARCH_MODELS = """
query SearchModels($query: String!, $limit: Int, $cursor: Int) {
  result: searchPrints2(query: $query, limit: $limit, offset: $cursor) {
    totalCount
    items {
      id
      name
      slug
      ratingAvg
      likesCount
      downloadCount
      datePublished
      mmu
      filesType
      category {
        id
        path {
          id
          name
          nameEn
        }
      }
      user {
        id
        handle
        publicUsername
        verified
      }
    }
  }
}
""".strip()

GQL_MODEL_LIST = """
query ModelList(
  $limit: Int!,
  $cursor: String,
  $categoryId: ID,
  $materialIds: [Int],
  $userId: ID,
  $printerIds: [Int],
  $licenses: [ID],
  $ordering: String,
  $hasModel: Boolean,
  $filesType: [FilterPrintFilesTypeEnum],
  $modelingApps: [ID],
  $includeUserGcodes: Boolean,
  $nozzleDiameters: [Float],
  $publishedDateLimitDays: Int,
  $featured: Boolean,
  $featuredNow: Boolean,
  $hasMake: Boolean,
  $competitionAwarded: Boolean
) {
  models: morePrints(
    limit: $limit
    cursor: $cursor
    categoryId: $categoryId
    materialIds: $materialIds
    printerIds: $printerIds
    licenses: $licenses
    userId: $userId
    ordering: $ordering
    hasModel: $hasModel
    filesType: $filesType
    modelingApps: $modelingApps
    nozzleDiameters: $nozzleDiameters
    includeUserGcodes: $includeUserGcodes
    publishedDateLimitDays: $publishedDateLimitDays
    featured: $featured
    featuredNow: $featuredNow
    hasMake: $hasMake
    competitionAwarded: $competitionAwarded
  ) {
    cursor
    items {
      id
      name
      slug
      ratingAvg
      likesCount
      downloadCount
      datePublished
      mmu
      category {
        id
        path {
          id
          name
          nameEn
        }
      }
      user {
        id
        handle
        publicUsername
        verified
      }
    }
  }
}
""".strip()

GQL_MODEL_DETAIL = """
query ModelDetail($id: ID!) {
  model: print(id: $id) {
    id
    slug
    name
    summary
    description
    ratingAvg
    ratingCount
    likesCount
    makesCount
    downloadCount
    displayCount
    filesCount
    commentCount
    remixCount
    datePublished
    modified
    printDuration
    numPieces
    weight
    nozzleDiameters
    usedMaterial
    layerHeights
    mmu
    filesType
    excludeCommercialUsage
    aiGenerated
    nsfw
    category {
      id
      path {
        id
        name
        nameEn
        description
      }
    }
    materials {
      id
      name
    }
    printer {
      id
      name
    }
    license {
      id
      disallowRemixing
    }
    tags {
      id
      name
    }
    user {
      id
      handle
      publicUsername
      verified
    }
    stls {
      id
      name
      folder
      fileSize
      filePreviewPath
      created
    }
    gcodes {
      id
      name
      folder
      fileSize
      printDuration
      layerHeight
      nozzleDiameter
      weight
    }
    slas {
      id
      name
      folder
      fileSize
    }
    otherFiles {
      id
      name
      folder
      fileSize
    }
    downloadPacks {
      id
      fileType
      fileSize
    }
  }
}
""".strip()

GQL_RELATED_MODELS = """
query RelatedModels($id: ID!, $limit: Int) {
  relatedModels: relatedPrints(id: $id, limit: $limit) {
    id
    name
    slug
    ratingAvg
    likesCount
    downloadCount
    mmu
    user {
      id
      handle
      publicUsername
    }
  }
}
""".strip()

GQL_GET_DOWNLOAD_LINK = """
mutation GetDownloadLink($id: ID!, $modelId: ID!, $fileType: DownloadFileTypeEnum!, $source: DownloadSourceEnum!) {
  getDownloadLink(id: $id, printId: $modelId, fileType: $fileType, source: $source) {
    ok
    errors {
      field
      messages
    }
    output {
      link
      count
      ttl
    }
  }
}
""".strip()

GQL_CATEGORIES = """
query Categories {
  categories {
    id
    name
    headline
    description
    level
    treeId
    children {
      id
      name
    }
    path {
      id
      name
    }
  }
}
""".strip()

GQL_PRINTERS = """
query Printers {
  printers {
    id
    name
    category
    isPrusa
    url
  }
}
""".strip()

GQL_MATERIALS = """
query Materials {
  materials {
    id
    name
    url
  }
}
""".strip()

GQL_LICENSES = """
query Licenses {
  licenses {
    id
    name
    abbreviation
    disallowRemixing
    freeModels
  }
}
""".strip()

GQL_MODELING_APPS = """
query ModelingApps {
  modelingApps {
    id
    name
  }
}
""".strip()

GQL_OPEN_CONTESTS = """
query OpenContests {
  contests: competitions(competitionStatus: open, limit: 25) {
    id
    slug
    name
    description
    isOpen
    openFrom
    openTo
    modelsCount: printsCount
    winnerPrize
  }
}
""".strip()


def parse_printables_model_id(raw: str) -> str:
    """Extract numeric Printables model ID from a numeric string, slug, or full printables.com URL.

    Examples:
      '1908174' -> '1908174'
      '1908174-battery-boxes-aaaaa9vbutton-cell-and-more' -> '1908174'
      'https://www.printables.com/model/1908174-battery-boxes-aaaaa9vbutton-cell-and-more' -> '1908174'
    """
    s = raw.strip()
    if s.isdigit():
        return s
    m_url = re.search(r"printables\.com/(?:[a-z]{2}/)?model/(\d+)", s, flags=re.IGNORECASE)
    if m_url:
        return m_url.group(1)
    m_lead = re.match(r"^(\d+)(?:-[a-zA-Z0-9_-]+)?$", s)
    if m_lead:
        return m_lead.group(1)
    raise ValueError(
        f"Could not extract numeric Printables model ID from '{raw}'. "
        "Pass an ID like '1908174' or URL like 'https://www.printables.com/model/1908174-...'"
    )


def format_printables_url(model_id: str, slug: str | None = None) -> str:
    if slug:
        return f"https://www.printables.com/model/{model_id}-{slug}"
    return f"https://www.printables.com/model/{model_id}"


class PrintablesClient:
    """Zero-dependency GraphQL client for https://api.printables.com/graphql/."""

    def __init__(
        self,
        endpoint: str = PRINTABLES_GRAPHQL_URL,
        client_uid: str = DEFAULT_CLIENT_UID,
        client_version: str = DEFAULT_CLIENT_VERSION,
        timeout: int = 25,
    ) -> None:
        self.endpoint = endpoint
        self.timeout = timeout
        self.headers = {
            "accept": "application/graphql-response+json, application/graphql+json, application/json",
            "accept-language": "en",
            "client-uid": client_uid,
            "content-type": "application/json",
            "graphql-client-version": client_version,
            "user-agent": DEFAULT_USER_AGENT,
        }

    def execute(
        self,
        operation_name: str,
        query: str,
        variables: dict[str, Any] | None = None,
    ) -> dict[str, Any]:
        payload: dict[str, Any] = {
            "operationName": operation_name,
            "query": query,
            "variables": variables or {},
        }
        req = urllib.request.Request(
            self.endpoint,
            data=json.dumps(payload).encode("utf-8"),
            headers=self.headers,
            method="POST",
        )
        try:
            with urllib.request.urlopen(req, timeout=self.timeout) as resp:
                body = json.loads(resp.read().decode("utf-8", errors="replace"))
        except urllib.error.HTTPError as exc:
            err_body = exc.read().decode("utf-8", errors="replace")
            raise RuntimeError(
                f"Printables GraphQL HTTP {exc.code} on {operation_name}: {err_body}"
            ) from exc

        if body.get("errors"):
            msgs = "; ".join(e.get("message", str(e)) for e in body["errors"])
            raise RuntimeError(f"Printables GraphQL error in {operation_name}: {msgs}")
        return body.get("data") or {}

    def quick_search(self, query: str, include_apps: bool = False) -> dict[str, Any]:
        return self.execute(
            "QuickSearch",
            GQL_QUICK_SEARCH,
            {"query": query, "apps": include_apps},
        )

    def search_models(self, query: str, limit: int = 20, offset: int = 0) -> dict[str, Any]:
        data = self.execute(
            "SearchModels",
            GQL_SEARCH_MODELS,
            {"query": query, "limit": limit, "cursor": offset},
        )
        return data.get("result") or {"totalCount": 0, "items": []}

    def list_models(
        self,
        limit: int = 20,
        ordering: str = "trending",
        category_id: str | None = None,
        published_days: int | None = None,
        featured: bool = False,
        competition_awarded: bool = False,
        has_make: bool = False,
        cursor: str | None = None,
    ) -> dict[str, Any]:
        data = self.execute(
            "ModelList",
            GQL_MODEL_LIST,
            {
                "limit": limit,
                "cursor": cursor,
                "categoryId": category_id,
                "ordering": ordering,
                "publishedDateLimitDays": published_days,
                "featured": featured,
                "competitionAwarded": competition_awarded,
                "hasMake": has_make,
            },
        )
        return data.get("models") or {"cursor": None, "items": []}

    def get_model_detail(self, model_id_or_url: str, include_related: int = 4) -> dict[str, Any]:
        model_id = parse_printables_model_id(model_id_or_url)
        data = self.execute("ModelDetail", GQL_MODEL_DETAIL, {"id": model_id})
        model = data.get("model")
        if not model:
            raise LookupError(f"Printables model '{model_id}' not found")
        if include_related > 0:
            rel_data = self.execute(
                "RelatedModels",
                GQL_RELATED_MODELS,
                {"id": model_id, "limit": include_related},
            )
            model["relatedModels"] = rel_data.get("relatedModels") or []
        return model

    def get_download_link(
        self,
        file_id: str,
        model_id_or_url: str,
        file_type: str = "stl",
        source: str = "model_detail",
    ) -> str:
        model_id = parse_printables_model_id(model_id_or_url)
        data = self.execute(
            "GetDownloadLink",
            GQL_GET_DOWNLOAD_LINK,
            {
                "id": str(file_id),
                "modelId": model_id,
                "fileType": file_type,
                "source": source,
            },
        )
        res = data.get("getDownloadLink") or {}
        if not res.get("ok") or not (res.get("output") or {}).get("link"):
            errs = res.get("errors") or "Unknown download link failure"
            raise RuntimeError(f"Failed to resolve download link for file {file_id} (model {model_id}): {errs}")
        return res["output"]["link"]

    def download_file_bytes(
        self,
        file_id: str,
        model_id_or_url: str,
        file_type: str = "stl",
    ) -> bytes:
        link = self.get_download_link(file_id, model_id_or_url, file_type=file_type)
        req = urllib.request.Request(link, headers={"user-agent": DEFAULT_USER_AGENT})
        with urllib.request.urlopen(req, timeout=self.timeout * 2) as resp:
            return resp.read()

    def get_metadata(self, topic: str) -> Any:
        topic_map = {
            "categories": ("Categories", GQL_CATEGORIES, "categories"),
            "printers": ("Printers", GQL_PRINTERS, "printers"),
            "materials": ("Materials", GQL_MATERIALS, "materials"),
            "licenses": ("Licenses", GQL_LICENSES, "licenses"),
            "apps": ("ModelingApps", GQL_MODELING_APPS, "modelingApps"),
            "contests": ("OpenContests", GQL_OPEN_CONTESTS, "contests"),
        }
        if topic not in topic_map:
            raise ValueError(f"Unknown metadata topic '{topic}'. Choose from: {', '.join(topic_map)}")
        op_name, query, key = topic_map[topic]
        return self.execute(op_name, query).get(key) or []


def filter_model_files(
    model_detail: dict[str, Any],
    extensions: Sequence[str] = (".3mf", ".stl"),
    pattern: str | None = None,
) -> list[dict[str, Any]]:
    """Collect and filter printable files (stls, slas, otherFiles, gcodes) from a ModelDetail response."""
    allowed_exts = {e.lower() if e.startswith(".") else f".{e.lower()}" for e in extensions if e}
    candidates: list[dict[str, Any]] = []
    for bucket, ftype in (
        ("stls", "stl"),
        ("slas", "sla"),
        ("otherFiles", "other"),
        ("gcodes", "gcode"),
    ):
        for item in model_detail.get(bucket) or []:
            name = item.get("name") or ""
            ext = Path(name).suffix.lower()
            if allowed_exts and ext not in allowed_exts:
                continue
            if pattern and not (
                fnmatch.fnmatch(name.lower(), pattern.lower())
                or fnmatch.fnmatch(f"{item.get('folder', '')}/{name}".lower(), pattern.lower())
            ):
                continue
            candidates.append(
                {
                    "id": str(item.get("id")),
                    "name": name,
                    "folder": item.get("folder") or "",
                    "fileSize": int(item.get("fileSize") or 0),
                    "fileType": ftype,
                    "ext": ext,
                }
            )
    return candidates


def format_inspection_markdown(
    model_meta: dict[str, Any] | None,
    inspections: Sequence[dict[str, Any]],
) -> str:
    """Format one or more .3mf reverse-engineering reports into a comprehensive Markdown document."""
    lines: list[str] = [
        "# Printables `.3MF` Reverse-Engineering & OpenSCAD Enhancement Report",
        "",
    ]
    if model_meta:
        mid = model_meta.get("id", "")
        slug = model_meta.get("slug", "")
        url = format_printables_url(str(mid), slug)
        author = (model_meta.get("user") or {}).get("publicUsername") or (model_meta.get("user") or {}).get("handle") or "Unknown"
        tags = ", ".join(f"`{t['name']}`" for t in (model_meta.get("tags") or [])[:15])
        lines.extend(
            [
                f"- **Printables Model**: [{model_meta.get('name', mid)}]({url}) (`ID: {mid}`)",
                f"- **Author**: `{author}` | **Likes**: `{model_meta.get('likesCount', 0)}` | **Downloads**: `{model_meta.get('downloadCount', 0)}` | **MMU / Multi-Color**: `{model_meta.get('mmu', False)}`",
                f"- **Summary**: {model_meta.get('summary') or '—'}",
                f"- **Tags**: {tags or '—'}",
                "",
            ]
        )

    for rep in inspections:
        cm = rep["combined_metrics"]
        sx, sy, sz = cm["size_mm"]
        lines.extend(
            [
                f"## File: `{rep['file']}`",
                "",
                f"- **Overall Envelope (`X × Y × Z`)**: `{sx:.2f} × {sy:.2f} × {sz:.2f} mm`",
                f"- **Total Mesh Volume**: `{cm['volume_cm3']:.2f} cm³` (`{cm['tris']:,}` triangles across `{rep['object_count']}` 3MF object(s))",
                f"- **Object Roles**: `{rep['primary_count']}` primary body, `{rep['color_inlay_count']}` flush multi-color inlay(s), `{rep['custom_support_count']}` custom support fin(s)",
                "",
                "### 1. 3MF Object Breakdown",
                "",
                "| Object ID | Name | Role | Size (`X × Y × Z mm`) | Z Range (`mm`) | Volume (`cm³`) | Triangles | Watertight |",
                "| :---: | :--- | :--- | :---: | :---: | :---: | ---: | :---: |",
            ]
        )
        for obj in rep["objects"][:25]:
            osx, osy, osz = obj["size_mm"]
            z0, z1 = obj["bbox_min"][2], obj["bbox_max"][2]
            wt = "Yes" if obj["is_watertight"] else "No"
            lines.append(
                f"| `{obj['id']}` | `{obj['name']}` | `{obj['role']}` | `{osx:.2f} × {osy:.2f} × {osz:.2f}` | `{z0:.2f} .. {z1:.2f}` | `{obj['volume_cm3']:.2f}` | {obj['triangles']:,} | {wt} |"
            )
        if len(rep["objects"]) > 25:
            lines.append(f"| … | *({len(rep['objects']) - 25} additional inlay/sub-part objects omitted)* | `color_inlay` | — | — | — | — | — |")
        lines.append("")

        if rep["cavities"]:
            lines.extend(
                [
                    "### 2. Extracted Socket / Cavity Tolerances & Hardware Fit",
                    "",
                    "| Count | Shape | Bore / Pocket Size (`mm`) | Floor `Z` (`mm`) | Floor Septum (`mm`) | Depth (`mm`) | Pitch (`mm`) | Rib Wall (`mm`) | Sourced Hardware Match |",
                    "| :---: | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |",
                ]
            )
            for cav in rep["cavities"]:
                size_s = (
                    f"Ø {cav['diameter_mm']:.2f}"
                    if cav["diameter_mm"]
                    else f"{cav['size_xy_mm'][0]:.2f} × {cav['size_xy_mm'][1]:.2f}"
                )
                pitch_s = f"{cav['pitch_mm']:.2f}" if cav["pitch_mm"] else "—"
                rib_s = f"{cav['min_wall_between_mm']:.2f}" if cav["min_wall_between_mm"] else "—"
                hint_s = cav["hardware_hint"] or "Custom compartment"
                lines.append(
                    f"| `{cav['count']}×` | `{cav['shape']}` | `{size_s}` | `{cav['z_floor_mm']:.2f}` | `{cav['floor_septum_mm']:.2f}` | `{cav['depth_to_top_mm']:.2f}` | `{pitch_s}` | `{rib_s}` | {hint_s} |"
                )
            lines.append("")

        if rep["dfm_insights"]:
            lines.extend(["### 3. DFM & OpenSCAD Design Insights", ""])
            for item in rep["dfm_insights"]:
                lines.append(f"- {item}")
            lines.append("")

        lines.extend(
            [
                "### 4. Extracted Parametric OpenSCAD Reference Snippet",
                "",
                "```openscad",
                rep["scad_snippet"],
                "```",
                "",
            ]
        )

    return "\n".join(lines)


# ------------------------------------------------------------------------------
# CLI Commands
# ------------------------------------------------------------------------------

def cmd_search(client: PrintablesClient, args: argparse.Namespace) -> int:
    if args.quick:
        res = client.quick_search(args.query, include_apps=args.apps)
        if args.json:
            print(json.dumps(res, indent=2))
            return 0
        models = (res.get("models") or {}).get("items") or []
        total = (res.get("models") or {}).get("totalCount", len(models))
        store_cnt = (res.get("store") or {}).get("totalCount", 0)
        coll_cnt = (res.get("collections") or {}).get("totalCount", 0)
        print(
            f"QuickSearch '{args.query}': {total} free model(s), {store_cnt} store model(s), {coll_cnt} collection(s)\n"
        )
        for m in models[: args.limit]:
            mid = m.get("id")
            slug = m.get("slug")
            print(f"  [{mid:>8}]  {m.get('name')}  ->  {format_printables_url(str(mid), slug)}")
        return 0

    res = client.search_models(args.query, limit=args.limit, offset=args.offset)
    if args.json:
        print(json.dumps(res, indent=2))
        return 0

    items = res.get("items") or []
    print(f"SearchModels '{args.query}' (showing {len(items)} of {res.get('totalCount', 0)} total):\n")
    print(f"{'ID':>9} | {'Likes':>6} | {'Downloads':>9} | {'MMU':^5} | {'Name & URL'}")
    print("-" * 88)
    for m in items:
        mid = str(m.get("id", ""))
        slug = m.get("slug", "")
        likes = m.get("likesCount", 0)
        dls = m.get("downloadCount", 0)
        mmu = "Yes" if m.get("mmu") else "No"
        name = m.get("name", "")
        print(f"{mid:>9} | {likes:>6} | {dls:>9} | {mmu:^5} | {name} ({format_printables_url(mid, slug)})")
    return 0


def cmd_list(client: PrintablesClient, args: argparse.Namespace) -> int:
    res = client.list_models(
        limit=args.limit,
        ordering=args.ordering,
        category_id=args.category_id,
        published_days=args.days,
        featured=args.featured,
        competition_awarded=args.awarded,
        has_make=args.has_make,
    )
    if args.json:
        print(json.dumps(res, indent=2))
        return 0

    items = res.get("items") or []
    print(f"Printables ModelList (ordering={args.ordering}, limit={args.limit}, count={len(items)}):\n")
    print(f"{'ID':>9} | {'Likes':>6} | {'Downloads':>9} | {'MMU':^5} | {'Name & URL'}")
    print("-" * 88)
    for m in items:
        mid = str(m.get("id", ""))
        slug = m.get("slug", "")
        likes = m.get("likesCount", 0)
        dls = m.get("downloadCount", 0)
        mmu = "Yes" if m.get("mmu") else "No"
        name = m.get("name", "")
        print(f"{mid:>9} | {likes:>6} | {dls:>9} | {mmu:^5} | {name} ({format_printables_url(mid, slug)})")
    return 0


def cmd_inspect(client: PrintablesClient, args: argparse.Namespace) -> int:
    model = client.get_model_detail(args.model, include_related=args.related)
    if args.json:
        print(json.dumps(model, indent=2))
        return 0

    mid = str(model.get("id", ""))
    slug = model.get("slug", "")
    user = model.get("user") or {}
    cat_path = " > ".join(
        p.get("nameEn") or p.get("name") or ""
        for p in ((model.get("category") or {}).get("path") or [])
    )
    tags = [t.get("name", "") for t in (model.get("tags") or [])]

    print(f"=== Printables Model {mid}: {model.get('name')} ===")
    print(f"URL          : {format_printables_url(mid, slug)}")
    print(f"Author       : {user.get('publicUsername')} (@{user.get('handle')})")
    print(f"Category     : {cat_path or '—'}")
    print(
        f"Stats        : {model.get('likesCount', 0)} likes | {model.get('downloadCount', 0)} downloads | "
        f"{model.get('makesCount', 0)} makes | rating {model.get('ratingAvg')}"
    )
    print(
        f"Print Specs  : MMU={model.get('mmu')} | Nozzle={model.get('nozzleDiameters')} | "
        f"Layers={model.get('layerHeights')} | Weight={model.get('weight')}g"
    )
    print(f"Summary      : {model.get('summary') or '—'}")
    print(f"Tags ({len(tags):2d})    : {', '.join(tags[:20])}")
    print("")

    stls = model.get("stls") or []
    print(f"Model Files ({len(stls)} STL/3MF/STEP file(s)):")
    for f in stls:
        fid = f.get("id")
        folder = f.get("folder") or "/"
        fname = f.get("name")
        fsize_kb = (int(f.get("fileSize") or 0)) / 1024.0
        print(f"  [{fid:>8}]  {folder:18s}  {fname:36s}  ({fsize_kb:7.1f} KB)")

    related = model.get("relatedModels") or []
    if related:
        print("\nRelated Models:")
        for r in related:
            rid = str(r.get("id", ""))
            print(
                f"  [{rid:>8}]  {r.get('name')} (likes={r.get('likesCount', 0)}, "
                f"downloads={r.get('downloadCount', 0)}) -> {format_printables_url(rid, r.get('slug'))}"
            )
    return 0


def cmd_download(client: PrintablesClient, args: argparse.Namespace) -> int:
    model = client.get_model_detail(args.model, include_related=0)
    mid = str(model.get("id"))
    exts = [x.strip() for x in args.ext.split(",") if x.strip()]
    files = filter_model_files(model, extensions=exts, pattern=args.filter)
    if args.file_id:
        wanted_ids = {x.strip() for x in args.file_id.split(",") if x.strip()}
        files = [f for f in files if f["id"] in wanted_ids]

    if not files:
        print(f"No matching files found on model {mid} (ext={args.ext}, filter={args.filter}).", file=sys.stderr)
        return 1

    files = files[: args.max_files]
    out_dir = (args.out_dir / f"printables_{mid}").resolve()
    out_dir.mkdir(parents=True, exist_ok=True)

    downloaded: list[dict[str, Any]] = []
    for f in files:
        sub = out_dir / (f["folder"].strip("/") if f["folder"] else "")
        sub.mkdir(parents=True, exist_ok=True)
        dest = sub / f["name"]
        raw = client.download_file_bytes(f["id"], mid, file_type=f["fileType"])
        dest.write_bytes(raw)
        downloaded.append({"id": f["id"], "name": f["name"], "path": str(dest), "bytes": len(raw)})
        if not args.json:
            print(f"Downloaded [{f['id']}] {f['name']} -> {dest} ({len(raw) / 1024.0:.1f} KB)")

    if args.json:
        print(json.dumps({"model_id": mid, "out_dir": str(out_dir), "files": downloaded}, indent=2))
    return 0


def cmd_analyze_3mf(client: PrintablesClient, args: argparse.Namespace) -> int:
    model_meta: dict[str, Any] | None = None
    inspections: list[dict[str, Any]] = []

    for target in args.targets:
        p = Path(target)
        if p.exists():
            threemf_paths = sorted(p.rglob("*.3mf")) if p.is_dir() else [p]
            for tp in threemf_paths[: args.max_files]:
                inspections.append(inspect_3mf_package(tp, label=tp.name))
        else:
            mid = parse_printables_model_id(target)
            model_meta = client.get_model_detail(mid, include_related=0)
            files = filter_model_files(model_meta, extensions=(".3mf",), pattern=args.filter)
            if not files:
                print(f"No .3mf files matching filter={args.filter!r} found on Printables model {mid}.", file=sys.stderr)
                return 1
            for f in files[: args.max_files]:
                raw = client.download_file_bytes(f["id"], mid, file_type=f["fileType"])
                if args.save_dir:
                    save_dir = (args.save_dir / f"printables_{mid}").resolve()
                    save_dir.mkdir(parents=True, exist_ok=True)
                    (save_dir / f["name"]).write_bytes(raw)
                label = f"{f['folder']}/{f['name']}" if f["folder"] else f["name"]
                inspections.append(inspect_3mf_package(raw, label=label))

    if not inspections:
        print("No .3mf files found to analyze.", file=sys.stderr)
        return 1

    if args.emit_scad:
        args.emit_scad.parent.mkdir(parents=True, exist_ok=True)
        scad_blocks = [rep["scad_snippet"] for rep in inspections]
        args.emit_scad.write_text("\n\n".join(scad_blocks) + "\n", encoding="utf-8")

    if args.markdown_report:
        args.markdown_report.parent.mkdir(parents=True, exist_ok=True)
        md_text = format_inspection_markdown(model_meta, inspections)
        args.markdown_report.write_text(md_text, encoding="utf-8")

    if args.json:
        print(
            json.dumps(
                {
                    "model": {
                        "id": model_meta.get("id"),
                        "name": model_meta.get("name"),
                        "slug": model_meta.get("slug"),
                    }
                    if model_meta
                    else None,
                    "inspections": inspections,
                },
                indent=2,
            )
        )
    else:
        print(format_inspection_markdown(model_meta, inspections))

    return 0


def cmd_metadata(client: PrintablesClient, args: argparse.Namespace) -> int:
    items = client.get_metadata(args.topic)
    if args.json:
        print(json.dumps(items, indent=2))
        return 0
    print(f"Printables Metadata ({args.topic}, count={len(items)}):")
    for item in items[: args.limit]:
        iid = item.get("id", "")
        name = item.get("name") or item.get("title") or ""
        extra = item.get("abbreviation") or item.get("category") or item.get("slug") or ""
        print(f"  [{str(iid):>6}]  {name} {f'({extra})' if extra else ''}")
    return 0


def build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=(
            "Examples:\n"
            "  # 1. QuickSearch or full SearchModels on Printables:\n"
            "  python3 scripts/printables_api.py search \"gridfinity organizer\" --limit 10\n"
            "  python3 scripts/printables_api.py search \"star trek\" --quick\n\n"
            "  # 2. Browse trending / popular models:\n"
            "  python3 scripts/printables_api.py list --ordering trending --limit 10\n\n"
            "  # 3. Inspect a model by ID or Printables URL (lists all .3mf/.stl files & tags):\n"
            "  python3 scripts/printables_api.py inspect 1908174\n"
            "  python3 scripts/printables_api.py inspect https://www.printables.com/model/1908174-battery-boxes-aaaaa9vbutton-cell-and-more\n\n"
            "  # 4. Reverse-engineer remote or local .3MF files into OpenSCAD dimensions & tolerances:\n"
            "  python3 scripts/printables_api.py analyze-3mf 1908174 --filter \"*AA.3mf\" --max-files 2\n"
            "  python3 scripts/printables_api.py analyze-3mf output/3mf/golden_snitch/golden_snitch_body.3mf\n"
        ),
    )
    sub = p.add_subparsers(dest="command", required=True)

    # search
    p_search = sub.add_parser("search", help="Search Printables models via SearchModels or QuickSearch")
    p_search.add_argument("query", help="Search query string")
    p_search.add_argument("--quick", action="store_true", help="Use QuickSearch query (autocomplete + category counts)")
    p_search.add_argument("--apps", action="store_true", help="Include apps in QuickSearch")
    p_search.add_argument("--limit", type=int, default=15, help="Max models to return (default: 15)")
    p_search.add_argument("--offset", type=int, default=0, help="Pagination offset for SearchModels (default: 0)")
    p_search.add_argument("--json", action="store_true", help="Output raw JSON")

    # list
    p_list = sub.add_parser("list", help="Browse Printables models via ModelList (trending, latest, popular)")
    p_list.add_argument("--ordering", default="trending", help="Sort order: trending, popular, latest, rating (default: trending)")
    p_list.add_argument("--category-id", help="Filter by Printables category ID")
    p_list.add_argument("--days", type=int, help="Limit to models published within N days")
    p_list.add_argument("--featured", action="store_true", help="Only featured models")
    p_list.add_argument("--awarded", action="store_true", help="Only contest-awarded models")
    p_list.add_argument("--has-make", action="store_true", help="Only models with community makes")
    p_list.add_argument("--limit", type=int, default=15, help="Number of models to fetch (default: 15)")
    p_list.add_argument("--json", action="store_true", help="Output raw JSON")

    # inspect
    p_insp = sub.add_parser("inspect", help="Fetch full ModelDetail, file list (.3mf/.stl), print specs, and related models")
    p_insp.add_argument("model", help="Printables model ID or full URL")
    p_insp.add_argument("--related", type=int, default=4, help="Number of related models to fetch (default: 4)")
    p_insp.add_argument("--json", action="store_true", help="Output raw JSON")

    # download
    p_dl = sub.add_parser("download", help="Download .3mf / .stl files from a Printables model via GetDownloadLink")
    p_dl.add_argument("model", help="Printables model ID or full URL")
    p_dl.add_argument("--ext", default="3mf,stl", help="Comma-separated file extensions to include (default: 3mf,stl)")
    p_dl.add_argument("--filter", help="Optional filename/folder glob filter (e.g. '*AA*.3mf')")
    p_dl.add_argument("--file-id", help="Comma-separated specific Printables file IDs to download")
    p_dl.add_argument("--max-files", type=int, default=5, help="Max files to download (default: 5)")
    p_dl.add_argument("--out-dir", type=Path, default=Path("/tmp/printables_dl"), help="Output directory (default: /tmp/printables_dl)")
    p_dl.add_argument("--json", action="store_true", help="Output raw JSON manifest")

    # analyze-3mf
    p_a3 = sub.add_parser(
        "analyze-3mf",
        help="Reverse-engineer local or remote Printables .3mf files to extract dimensions, bore tolerances, flush inlays, and OpenSCAD code",
    )
    p_a3.add_argument("targets", nargs="+", help="Local .3mf file(s)/dir(s) OR Printables model ID / URL")
    p_a3.add_argument("--filter", help="Filename glob filter when target is a Printables model ID/URL (e.g. '*AA.3mf')")
    p_a3.add_argument("--max-files", type=int, default=3, help="Max .3mf files to analyze per target (default: 3)")
    p_a3.add_argument("--save-dir", type=Path, help="Optional directory to save downloaded .3mf files")
    p_a3.add_argument("--emit-scad", type=Path, help="Write extracted parametric OpenSCAD snippet(s) to .scad file")
    p_a3.add_argument("--markdown-report", type=Path, help="Save Markdown analysis report to path")
    p_a3.add_argument("--json", action="store_true", help="Output structured JSON report")

    # metadata
    p_meta = sub.add_parser("metadata", help="Query Printables categories, materials, printers, licenses, apps, or contests")
    p_meta.add_argument(
        "topic",
        choices=["categories", "printers", "materials", "licenses", "apps", "contests"],
        help="Metadata catalog to query",
    )
    p_meta.add_argument("--limit", type=int, default=40, help="Max entries to display (default: 40)")
    p_meta.add_argument("--json", action="store_true", help="Output raw JSON")

    return p


def main(argv: list[str] | None = None) -> int:
    args = build_parser().parse_args(argv)
    client = PrintablesClient()

    dispatch = {
        "search": cmd_search,
        "list": cmd_list,
        "inspect": cmd_inspect,
        "download": cmd_download,
        "analyze-3mf": cmd_analyze_3mf,
        "metadata": cmd_metadata,
    }
    return dispatch[args.command](client, args)


if __name__ == "__main__":
    raise SystemExit(main())
