#!/usr/bin/env python3
"""Récupérer les PDF absents ou mis à jour dans le flux RSS."""

import argparse
from email.utils import parsedate_to_datetime
import os
from pathlib import Path
import re
import shutil
import tempfile
from urllib.parse import urlsplit
from urllib.request import urlopen
import xml.etree.ElementTree as ET


def download(destination, feed_url):
    destination.mkdir(parents=True, exist_ok=True)
    origin = urlsplit(feed_url)
    if origin.scheme not in ("https", "http"):
        raise ValueError("Le flux doit utiliser HTTP ou HTTPS.")
    with urlopen(feed_url, timeout=60) as response:
        feed = ET.parse(response)
    for item in feed.findall("./channel/item"):
        enclosure = item.find("enclosure")
        if enclosure is None or enclosure.get("type") != "application/pdf":
            continue
        url = enclosure.get("url", "")
        parsed = urlsplit(url)
        name = parsed.path.rsplit("/", 1)[-1]
        if (parsed.scheme, parsed.netloc) != (origin.scheme, origin.netloc) or not re.fullmatch(
            r"[a-zA-Z0-9][a-zA-Z0-9_-]*\.pdf", name
        ) or parsed.path != origin.path.rsplit("/", 1)[0] + "/" + name or parsed.query or parsed.fragment:
            raise ValueError(f"URL de PDF non autorisée : {url}")
        updated = parsedate_to_datetime(item.findtext("pubDate", "")).timestamp()
        target = destination / name
        if target.is_symlink():
            raise ValueError(f"Lien symbolique non autorisé : {target}")
        if target.is_file() and target.stat().st_mtime >= updated:
            continue
        temporary = None
        try:
            with urlopen(url, timeout=60) as response, tempfile.NamedTemporaryFile(
                dir=destination, delete=False
            ) as output:
                temporary = output.name
                if response.read(5) != b"%PDF-":
                    raise ValueError(f"Le document reçu n’est pas un PDF : {name}")
                output.write(b"%PDF-")
                shutil.copyfileobj(response, output)
            os.utime(temporary, (updated, updated))
            os.replace(temporary, target)
            print(f"Mis à jour : {target}")
        finally:
            if temporary and os.path.exists(temporary):
                os.unlink(temporary)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("destination", nargs="?", type=Path, default=Path.home() / "dev/cheatsheets")
    parser.add_argument("--feed-url", default="https://tiogars.github.io/cheatsheets/rss.xml")
    args = parser.parse_args()
    try:
        download(args.destination.expanduser(), args.feed_url)
    except Exception as error:
        parser.exit(1, f"Échec de la récupération : {error}\n")
