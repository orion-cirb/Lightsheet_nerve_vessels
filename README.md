# Lightsheet_nerve_vessels

* **Date:** December 2026
* **Software:** Fiji

### Images description

3D light-sheet images of a whole nerve (0.65 × 0.65 × 3 µm voxels), opened with Bio-Formats.

3 channels:
  1. Veins (EPHB4)
  2. Arteries (Cx40)
  3. All vessels (Pecam) — the one analyzed

Planes 1 to 100 are analyzed.

### Usage

Open the **whole** image in Fiji (not a crop: the automatic threshold depends on the black around the nerve), then
*Plugins > Macros > Run…* and choose `lightsheet_nerve_vessels.ijm`. There are no settings to enter.

### Plugin description

* Filter channel 3: median (radius 2 px) + Gaussian blur (σ 1 px) + Subtract Background (rolling ball 15 px)
* Two-level threshold on the whole stack:
    * high = Triangle (190 on the test nerve), low = 3/4 of it (143)
    * pixels above the low threshold are kept only if they touch, in 3D, pixels above the high one (MorphoLibJ
      Morphological Reconstruction 3D): faint parts of vessels are joined, isolated noise is not
* Clean the mask: Close (5 iterations, count 2) + Fill Holes
* Vessel diameter: Local Thickness on each plane of the mask (not on a projection, where vessels at different
  depths merge)
* Max projection of the diameter map with the Fire LUT

### Output

* `vessels_mask`: 3D binary mask of the vessels
* `local_thickness`: diameter of the vessels in µm, plane by plane
* `MAX_local_thickness`: its max projection (Fire)

Whole test nerve: about 11 min on 4 cores; vessels 0.75 % of the volume, mean diameter 8.5 µm (median 7.6).

### Notes

* Local Thickness gives each pixel the diameter of the largest disc inside the vessel that covers it, so bulges,
  junctions and vessel ends show as round spots.
* Choice of the low threshold, whole test nerve: single threshold 0.52 % of the volume (faint vessels cut into dots),
  3/4 0.75 %, 2/3 0.87 % (more halo around vessels and diffuse patches). 3/4 was kept.

### Dependencies

* **MorphoLibJ** Fiji plugin (IJPB-plugins update site)
* **Local Thickness** Fiji plugin (included in Fiji)

### Version history

* December 2026: first version.
