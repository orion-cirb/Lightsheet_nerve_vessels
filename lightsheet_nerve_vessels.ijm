// lightsheet_nerve_vessels.ijm - segments the vessels (channel 3, planes 1-100) and measures their diameter.
// Use: open the WHOLE image in Fiji (not a crop: the Triangle threshold depends on the black around the nerve),
// then Plugins > Macros > Run... and pick this file.
// Needs MorphoLibJ (IJPB-plugins update site) and Local Thickness (included in Fiji).
// Result: "vessels_mask" (3D mask), "local_thickness" (diameter per plane, um)
// and its max projection (Fire LUT).

setBatchMode(true);
setOption("BlackBackground", true);

// 1. Copy channel 3, planes 1 to 100
run("Duplicate...", "title=filtered duplicate channels=3 slices=1-100");

// 2. Filters: median (rounder edges, less noise), light blur, then remove the tissue background
run("Median...", "radius=2 stack");
run("Gaussian Blur...", "sigma=1 stack");
run("Subtract Background...", "rolling=15 stack");

// 3. Two-level threshold
//    high = Triangle on the whole stack (190 on the whole nerve), low = 3/4 of it (143)
setAutoThreshold("Triangle dark stack");
getThreshold(high, top);
low = round(high * 3 / 4);
print("Threshold high " + high + ", low " + low);
//    low mask: everything above the low threshold
run("Duplicate...", "title=low duplicate");
setThreshold(low, top);
run("Convert to Mask", "method=Default background=Dark black");
//    high mask: only the bright vessels
selectImage("filtered");
setThreshold(high, top);
run("Convert to Mask", "method=Default background=Dark black");
//    keep the low pixels only where they touch (in 3D) a high pixel:
//    faint vessel parts are joined, isolated noise is not
run("Morphological Reconstruction 3D", "marker=filtered mask=low type=[By Dilation] connectivity=26");
rename("vessels_mask");
close("filtered");
close("low");

// 4. Clean the mask: close small gaps (5 iterations), then fill the holes inside the vessels
selectImage("vessels_mask");
run("Options...", "iterations=5 count=2 black pad do=Close stack");
run("Fill Holes", "stack");

// 5. Diameter: Local Thickness on each plane of the mask
//    (not on a projection, where vessels at different depths merge)
getVoxelSize(vx, vy, vz, unit);
newImage("local_thickness", "32-bit black", getWidth(), getHeight(), nSlices);
setVoxelSize(vx, vy, vz, unit);
for (z = 1; z <= nSlices; z++) {
	selectImage("vessels_mask");
	setSlice(z);
	run("Duplicate...", "title=plane");
	run("Local Thickness (masked, calibrated, silent)");
	run("Select All");
	run("Copy");
	close();              // Local Thickness result
	close("plane");
	selectImage("local_thickness");
	setSlice(z);
	run("Paste");
}
run("Select None");

// 6. Max projection of the diameter, coloured with Fire
run("Z Project...", "projection=[Max Intensity]");
run("Fire");
resetMinAndMax();
setBatchMode("exit and display");
