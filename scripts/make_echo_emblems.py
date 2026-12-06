"""Generates the Echo emblem art: Emblems/*.tga.

Needs shapely and Pillow. Run from the repository root.

Every visible part is a texture covering the same 128 x 64 design space:
  <Design>Base.tga            the unlit emblem
  <Design>Lit1, 2, 3.tga      each lit piece
  <Design>Glow1, 2, 3.tga     its halo, outside the dark outline
  <Design>Burst.tga           the whole emblem's wider halo, for the pulse
Design space is 128 x 64, y down, centered on the bar's center.
The seal icon emblems (Circles, Squares) are three rings around icon slots;
the addon draws the seal's icon inside each ring, through IconMask.tga for
circles. Their slot geometry must match ICON_SLOTS in Echo.lua.
SquareBoxBase.tga and CircleBoxBase.tga are one unlit ring each, centered, for
the active seal's box beside the seal icon emblems (the other shape: squares
beside Circles, a circle beside Squares). Echo.lua places them.
"""
import math
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter
from shapely.affinity import scale, translate
from shapely.geometry import LineString, Point, Polygon, box
from shapely.ops import unary_union

OUT = Path("PallySealCooldowns/Emblems")
WIDTH, HEIGHT = 128, 64
OUTLINE, GLOW, BURST, CUT = 1.3, 3.5, 5.5, 0.55


def curve(*segments):
    """Points of cubic Beziers: a start point, then control-control-end."""
    points = [segments[0]]
    for c1, c2, end in segments[1:]:
        start = points[-1]
        for step in range(1, 13):
            t = step / 12
            u = 1 - t
            points.append(tuple(u**3 * start[i] + 3 * u * u * t * c1[i]
                                + 3 * u * t * t * c2[i] + t**3 * end[i] for i in (0, 1)))
    return points


def line(a, b):
    return (a, b, b)


def mirror(shape):
    return scale(shape, -1, 1, origin=(0, 0))


def cut(shape, *lines):
    return shape.difference(unary_union([LineString(points).buffer(CUT) for points in lines]))


def crest():
    outline = Polygon(curve((-13, -3), ((-22, -14), (-40, -15), (-58, -12)),
                            ((-54, -7), (-50, -6), (-45, -5.5)), ((-47, -3), (-43, 0), (-37, 0)),
                            ((-38, 3), (-33, 6), (-27, 5.5)), ((-25, 9), (-17, 9), (-12, 5)),
                            line((-12, 5), (-13, -3))))
    wing = cut(outline, curve((-16, 1), ((-26, -2), (-34, -6), (-45, -5.5))),
               curve((-16, 4), ((-23, 4), (-30, 2), (-37, 0))))
    star = Polygon([(r * math.cos(a), r * math.sin(a)) for r, a in
                    ((8 if i % 2 else 14, math.pi * i / 8 - math.pi / 2) for i in range(16))])
    return [wing, mirror(wing), star]


def wax():
    blob = Polygon(curve((0, -11.5), ((4, -12.5), (7, -10), (9, -8)), ((12, -5), (12, -1), (11, 3)),
                         ((10, 8), (6, 10), (2, 11.5)), ((-3, 12.5), (-7, 10), (-9.5, 7)),
                         ((-12, 3), (-12, -2), (-10, -6)), ((-8, -10), (-4, -11), (0, -11.5))))
    w, r = 1.5, 6
    cross = Polygon([(-w, -r), (w, -r), (w, -w), (r, -w), (r, w), (w, w),
                     (w, r), (-w, r), (-w, w), (-r, w), (-r, -w), (-w, -w)])
    seal = blob.difference(cross)
    return [translate(seal, x) for x in (-30, 0, 30)]


def gems():
    def gem(width, height, inner):
        return cut(Polygon([(0, -height), (width, 0), (0, height), (-width, 0)]),
                   [(-width, 0), (width, 0)], [(0, -height), (-inner, 0), (0, height), (inner, 0), (0, -height)])
    return [translate(gem(12, 9, 4), -32), translate(gem(12, 9, 4), 32), gem(17, 14, 6)]


# Matches Echo.lua: slot centers, outer and inner (icon) half-sizes.
SLOT_X, SLOT_OUTER, SLOT_INNER = (-30, 0, 30), 12, 9.5


def icon_rings(round_, slots=SLOT_X):
    def ring(x):
        if round_:
            return Point(x, 0).buffer(SLOT_OUTER, 64).difference(Point(x, 0).buffer(SLOT_INNER, 64))
        outer = box(-SLOT_OUTER + 2, -SLOT_OUTER + 2, SLOT_OUTER - 2, SLOT_OUTER - 2).buffer(2)
        inner = box(-SLOT_INNER, -SLOT_INNER, SLOT_INNER, SLOT_INNER)
        return translate(outer.difference(inner), x)
    return [ring(x) for x in slots]


def icon_mask():
    """A white disc on transparent, the round cut-out for circle icons."""
    size, over = 64, 8
    image = Image.new("L", (size * over, size * over), 0)
    ImageDraw.Draw(image).ellipse((0, 0, size * over - 1, size * over - 1), fill=255)
    disc = Image.new("RGBA", (size, size), (255, 255, 255, 0))
    disc.putalpha(image.resize((size, size), Image.LANCZOS))
    disc.save(OUT / "IconMask.tga")


def border(inner):
    """A frame around an icon: left and right halves, then the top. Outer half 25."""
    outer = 25
    ring = box(-outer + 3, -outer + 3, outer - 3, outer - 3).buffer(3).difference(
        box(-inner + 1, -inner + 1, inner - 1, inner - 1).buffer(1))
    top = Polygon([(0, 0), (-40, -40), (40, -40)])
    sides = ring.difference(top.buffer(0.4))
    return [sides.intersection(box(-40, -40, -0.6, 40)), sides.intersection(box(0.6, -40, 40, 40)),
            ring.intersection(top.buffer(-0.4))]


def solid(shape):
    """The shape without its cut details, for outlines and halos."""
    closed = shape.buffer(CUT + 0.1).buffer(-CUT - 0.1)
    parts = getattr(closed, "geoms", [closed])
    return unary_union([Polygon(part.exterior) for part in parts])


def polygons(shape):
    return [part for part in getattr(shape, "geoms", [shape]) if not part.is_empty]


def mask(shape, size, blur=0):
    over = 8
    image = Image.new("L", (size * over, size * over // 2), 0)
    draw = ImageDraw.Draw(image)
    unit = size * over / WIDTH

    def ring(points):
        return [((x + WIDTH / 2) * unit, (y + HEIGHT / 2) * unit) for x, y in points.coords]
    for part in polygons(shape):
        draw.polygon(ring(part.exterior), fill=255)
        for hole in part.interiors:
            draw.polygon(ring(hole), fill=0)
    if blur:
        image = image.filter(ImageFilter.GaussianBlur(blur * unit))
    return image.resize((size, size // 2), Image.LANCZOS)


def tinted(shape, rgb, size, blur=0):
    image = Image.new("RGBA", (size, size // 2), (*rgb, 0))
    image.putalpha(mask(shape, size, blur))
    return image


def write_base(name, pieces):
    """The unlit art; returns the outline, which halos keep clear of."""
    solids = [solid(piece) for piece in pieces]
    outline = unary_union([part.buffer(OUTLINE) for part in solids])
    rim = unary_union([part.buffer(0.2).difference(part.buffer(-0.8)) for part in solids])
    base = tinted(outline, (18, 12, 5), 256)
    base.alpha_composite(tinted(unary_union(pieces), (48, 37, 26), 256))
    base.alpha_composite(tinted(rim, (154, 122, 76), 256))
    base.save(OUT / f"{name}Base.tga")
    return solids, outline


def write_design(name, pieces, within=None):
    solids, outline = write_base(name, pieces)
    inside = mask(outline, 128)

    def halo(shape, spread, blur):
        image = tinted(shape.buffer(spread), (255, 255, 255), 128, blur)
        # Keep the dark outline and the pieces clear of the halo.
        alpha = ImageChops.subtract(image.getchannel("A"), inside)
        if within is not None:
            alpha = ImageChops.multiply(alpha, mask(within, 128))
        image.putalpha(alpha)
        return image
    for index, piece in enumerate(pieces):
        tinted(piece, (255, 255, 255), 256).save(OUT / f"{name}Lit{index + 1}.tga")
        halo(solids[index], 2.5, 1.2).save(OUT / f"{name}Glow{index + 1}.tga")
    halo(unary_union(solids), 4, 1.5).save(OUT / f"{name}Burst.tga")


if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    for design, build in (("Crest", crest), ("Wax", wax), ("Gems", gems)):
        write_design(design, build())
    write_design("Circles", icon_rings(True))
    write_design("Squares", icon_rings(False))
    write_base("SquareBox", icon_rings(False, (0,)))
    write_base("CircleBox", icon_rings(True, (0,)))
    icon_mask()
    # Around the large icon, whose edge is the inner one; and over the edge of
    # the Essential icon, glowing only inward to spare its neighbors.
    write_design("Border", border(25 * 26 / 30))
    write_design("BorderIn", border(21), box(-25, -25, 25, 25))
