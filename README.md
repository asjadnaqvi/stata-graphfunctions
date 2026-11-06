
![StataMin](https://img.shields.io/badge/stata-15-blue) ![issues](https://img.shields.io/github/issues/asjadnaqvi/stata-graphfunctions) ![license](https://img.shields.io/github/license/asjadnaqvi/stata-graphfunctions) ![Stars](https://img.shields.io/github/stars/asjadnaqvi/stata-graphfunctions) ![version](https://img.shields.io/github/v/release/asjadnaqvi/stata-graphfunctions) ![release](https://img.shields.io/github/release-date/asjadnaqvi/stata-graphfunctions)

[Installation](#Installation) | [Examples](#Examples) | [Feedback](#Feedback) | [Change log](#Change-log)

---


<img width="100%" alt="graphfunctions_banner" src="https://github.com/user-attachments/assets/bad6ac20-65bd-4782-b60e-b9e8edb02ea3" />



# graphfunctions v1.8
*(06 Nov 2026)*

A modular grammar-of-graphics toolkit for Stata data visualizations.

The program contains a set of programs that allow users to build custom visualizations from the bottom up.

This package contains the following programs:


|Program|Version|Updated|Description|
|----| ---- | ---- | ----- |
| [shapes](#shapes) | 1.5 | 06 Nov 2026 | Contains `shapes circle`, `shapes pie`, `shapes square`, `shapes rotate`, `shapes area`, `shapes translate`, `shapes dilate`, `shapes stretch`, `shapes round` |
| [arc](#arc) | 1.5 | 06 Nov 2026 | Draw major and minor arcs between two points |
| [radscatter](#radscatter) | 1.1 | 06 Nov 2026 | Generate scatter points and angles in polar coordinates |
| [labrepel](#labrepel) | 1.1 | 06 Nov 2026 | Repel overlapping text labels |
| [labsplit](#labsplit) | 1.3 | 06 Nov 2026 | Text wrapper for labels |
| [catspline](#catspline) | 1.31 | 06 Nov 2026 | Catmull-Rom splines |
| [isoline](#isoline) | 1.1 | 06 Nov 2026 | Generate contour line segments and filled depth-band polygons |


In the pipeline:

- Options for frames, and temp frames.
- Additional version control. All commands require Stata 15 or higher.
- More checks to individual programs.

## Installation

Version 1.8 requires **Stata 15 or newer** for every command, including the `shape` alias. Earlier package releases have their own minimum requirements.

After installing the current version, run [graphfunctions_release_checks.do](graphfunctions_release_checks.do) for targeted release regressions. The test clears the data in memory.

The package can be installed via SSC or GitHub. The GitHub version, *might* be more recent due to bug fixes, feature updates etc, and *may* contain syntax improvements and changes in *default* values. See version numbers below. Eventually the GitHub version is published on SSC.

SSC (**v1.7**):

```stata
ssc install graphfunctions, replace
```

GitHub (**v1.8**):

```stata
net install graphfunctions, from("https://raw.githubusercontent.com/asjadnaqvi/stata-graphfunctions/main/installation/") replace
```

See the help file `help graphfunctions` for details. 


If you want to make a clean figure, then it is advisable to load a clean scheme, especially if you are not using newer Stata versions. My own setting is the following:

```stata
ssc install schemepack, replace
set scheme white_tableau  
graph set window fontface "Arial Narrow"
```


## isoline
*(v1.1: 06 Nov 2026; Stata 15+)*

Generate contour coordinates from numeric `x y z` observations using inverse-distance weighting (IDW) or nearest-neighbor interpolation. Optional Gaussian surface smoothing applies consistently to lines and fills.

Syntax:

```stata
isoline x y z [if] [in], [ method(idw|nearest) power(num) levels(numlist) n(int) smooth(num) fill genx(newvar) geny(newvar) genz(newvar) genid(newvar) genorder(newvar) replace ]
```

Load the sandstone depth data:

```stata
use https://www.stata-press.com/data/r19/sandstone, clear

rename easting x
rename northing y
rename depth z

twoway scatter y x, msize(0.2) colorvar(z) colorlevels(5)
```

![Sandstone observations colored by depth](figures/contour1.png)

Generate IDW contours with moderate smoothing and a separate line color for each depth. By default, five contour levels are selected inside the sampled depth range:

```stata

isoline x y z, method(idw) power(2) n(60) smooth(.05)
local cuts `r(levels)'

local linecolors "navy blue teal orange maroon"
local lines
local linelegend
local k = 1
foreach depth of local cuts {
    
    local color : word `k' of `linecolors'
    local lines `lines' (line _y _x if _z == `depth' | missing(_z), ///
        cmissing(n) lcolor(`color') lwidth(thin))
    local label : display %9.1f `depth'
    local linelegend `"`linelegend' `k' "`label'""'

	local ++k
}

// plot
twoway `lines', aspectratio(1) legend(order(`linelegend') size(small)) ///
    title("Sandstone depth contours") xtitle("Easting") ytitle("Northing")
```

![IDW contours with Gaussian smoothing](figures/contour2.png)

Generate filled bands using the same settings and overlay the contour lines. Five boundaries give six possible bands. Custom output names retain the line coordinates:

```stata
isoline x y z, method(idw) n(60) levels(`cuts') smooth(.05) fill ///
    genx(_fx) geny(_fy) genz(_band) genid(_fid) genorder(_forder)

local bands = r(N_bands)
local fillcolors "ltblue cyan emerald gold orange cranberry"
local areas
local filllegend

forvalues k = 1/`bands' {
    local color : word `k' of `fillcolors'
    local areas `areas' (area _fy _fx if _band == `k' | missing(_band), ///
        nodropbase cmissing(n) fcolor(`color') fintensity(100) ///
        lcolor(`color') lwidth(vthin))
    if `k' == 1 {
        local upper : word 1 of `cuts'
        local label : display "< " %9.1f `upper'
    }
    else {
        local prev = `k' - 1
        local lower : word `prev' of `cuts'
        if `k' == `bands' local label : display ">= " %9.1f `lower'
        else {
            local upper : word `k' of `cuts'
            local label : display %9.1f `lower' " to " %9.1f `upper'
        }
    }
    local filllegend `"`filllegend' `k' "`label'""'
}

twoway `areas' `lines', aspectratio(1) ///
    legend(order(`filllegend') size(small)) ///
    title("Sandstone depth bands") xtitle("Easting") ytitle("Northing")
```

![Filled depth bands with matching contour lines](figures/contour3.png)

For comparison, use nearest-neighbor interpolation with lighter smoothing:

```stata
isoline x y z, method(nearest) n(60) levels(`cuts') smooth(.02) replace

twoway line _y _x, cmissing(n) lcolor(teal) ///
    aspectratio(1) legend(off) title("Nearest-neighbor contours") ///
    xtitle("Easting") ytitle("Northing")
```

![Nearest-neighbor contours with light smoothing](figures/contour4.png)

### Comparing interpolation and smoothing

The following comparison holds contour depths, grid resolution, axes, and styling fixed. Rows compare IDW and nearest-neighbor interpolation; columns increase Gaussian smoothing from `0` to `.02`, `.05`, and `.10`.

```stata
local panels
local panel = 1
foreach method in idw nearest {
    foreach strength in 0 .02 .05 .10 {
        
        isoline x y z, method(`method') n(80) levels(`cuts') ///
            smooth(`strength') replace
        twoway line _y _x, cmissing(n) lcolor(navy) lwidth(thin) ///
            aspectratio(1) legend(off) ///
            xlabel(30000(10000)50000) ylabel(60000(10000)90000) ///
            xscale(range(28000 50000)) yscale(range(60000 90000)) ///
            title("`method': smooth(`strength')", size(medsmall)) ///
            xtitle("Easting") ytitle("Northing") ///
            name(isoline_compare`panel', replace) nodraw
        local panels `panels' isoline_compare`panel'

	local ++panel
    }
}
graph combine `panels', cols(4) xcommon ycommon ///
    title("Interpolation and Gaussian smoothing") ///
    subtitle("Same depth levels and 80 x 80 grid in every panel") ///
    xsize(16) ysize(9)
graph drop `panels'
```

![IDW and nearest-neighbor contours at four smoothing strengths](figures/contour5.png)

With `smooth(0)`, nearest-neighbor contours reflect abrupt changes in the gridded surface. Increasing smoothing rounds these features and can remove small islands or entire contour levels. It changes the estimated surface, not just the appearance of the lines.

### Comparing IDW distance powers

IDW `power()` controls distance decay rather than Gaussian smoothing. Compare powers `1`, `2`, and `4`, first without smoothing and then with `smooth(.05)`:

```stata
local panels
local panel = 1
foreach strength in 0 .05 {
    foreach distancepower in 1 2 4 {

        isoline x y z, method(idw) power(`distancepower') n(80) ///
            levels(`cuts') smooth(`strength') replace
        twoway line _y _x, cmissing(n) lcolor(navy) lwidth(thin) ///
            aspectratio(1) legend(off) ///
            xlabel(30000(10000)50000) ylabel(60000(10000)90000) ///
            xscale(range(28000 50000)) yscale(range(60000 90000)) ///
            title("power(`distancepower'), smooth(`strength')", size(medsmall)) ///
            xtitle("Easting") ytitle("Northing") ///
            name(isoline_power`panel', replace) nodraw
        local panels `panels' isoline_power`panel'

        local ++panel

    }
}

graph combine `panels', cols(3) xcommon ycommon ///
    title("IDW distance power and smoothing") ///
    subtitle("Same depth levels and 80 x 80 grid in every panel") ///
    xsize(12) ysize(9)
graph drop `panels'
```

![IDW powers 1, 2, and 4 with and without smoothing](figures/contour6.png)

Higher powers emphasize nearby observations; lower powers spread influence more broadly. All panels use the same depth cuts rather than choosing new levels for each result.

### Isolines and sample points

Overlay the original observations on simple contour lines:

```stata
isoline x y z, method(idw) n(60) levels(`cuts') smooth(.05) replace

twoway ///
    (line _y _x, cmissing(n) lcolor(navy) lwidth(thin)) ///
    (scatter y x, msymbol(o) msize(tiny) mcolor(maroon)), ///
    aspectratio(1) legend(order(1 "Isolines" 2 "Sample points")) ///
    title("Isolines and sample points") xtitle("Easting") ytitle("Northing")
```

![Simple isolines with original sample points](./figures/contour7.png)


See `help isoline` for custom output names and stored results.

## labsplit 
*(v1.3: 06 Nov 2026)*

Split text labels by character length or word position, with optional strict wrapping.

Syntax:

```stata
labsplit stringvar [if] [in], [ wrap(int) n(int) word(int) strict generate(newvar) replace ]
```

Specify either `wrap()` (or its alias `n()`) or `word()`. The command counts Unicode characters and leaves output empty outside the selected sample. Use `replace` to overwrite the output.

Examples:

```stata
clear
set obs 5
gen x = 1
gen y = _n

gen mylab = ""

replace mylab = "Test this really-hyphenated label." in 1
replace mylab = "Yet another label to test." in 2
replace mylab = "This is the third label" in 3
replace mylab = "How about we test this label as well" in 4
replace mylab = "Finally we are at the fifth label" in 5

```

Let's test the `labsplit` command:

```stata
labsplit mylab, wrap(10) gen(newlab1)
labsplit mylab, wrap(10) gen(newlab2) strict
labsplit mylab, word(2) gen(newlab3)
```

Code for figures:

```stata
twoway (scatter y x, mlabel(mylab)   mlabsize(3)), title("Standard")
twoway (scatter y x, mlabel(newlab1) mlabsize(3)), title("Wrapping")

twoway (scatter y x, mlabel(newlab2) mlabsize(3)), title("Wrapping strict") 
twoway (scatter y x, mlabel(newlab3) mlabsize(3)), title("Word wrap")
```

<img src="./figures/labsplit0.png" width="50%"><img src="./figures/labsplit1.png" width="50%">
<img src="./figures/labsplit2.png" width="50%"><img src="./figures/labsplit3.png" width="50%">

## labrepel
*(v1.1: 06 Nov 2026)*

Repel overlapping text labels in scatter plots and other visualizations to improve readability.

Syntax:

```stata
labrepel y x [if] [in], label(stringvar) [ seed(int) nodetail options ]
```

`seed()` sets Stata's random-number seed; `nodetail` suppresses diagnostics. Constant coordinate axes require explicit increasing `xlimit()`/`ylimit()`.

See `help labrepel` after installation.

Examples:

Let's start with a classic scatter plot with marker labels:

```stata
sysuse auto, clear

twoway 	///
	(scatter weight price , msym(circle) msize(1) mcolor(eltblue) mlcolor(none) mlabel(make)  mlabsize(1.8) mlabpos(0))	///
	, legend(off)
```
We can see that there are huge label overlaps:

<img src="./figures/labrepel_norepel.png" width="100%">

Let's repel these labels:

```stata
labrepel weight price, label(make) push(3) maxiter(40)
```

The above command also displays details about the algorithm. These can be turned off by adding the option `nodetail`. The command also generates two new variables `_xcoord` and `_ycoord` that give us the _x_ and _y_ coordinates of the displaced labels. We can plot these labels without markers and add spikes using `pcspike` as guiding lines to the original scatter points:

```stata
twoway 	///
	(scatter weight price , msym(circle) mcolor(eltblue) mlcolor(none))	///
	(scatter _ycoord _xcoord, mcolor(none) mlabel(make)  mlabsize(1.8) mlabpos(0)) ///
	(pcspike weight price  _ycoord _xcoord, lcolor(gs13) lw(0.1))	///
	, legend(off)
```

<img src="./figures/labrepel.png" width="100%">

The algorithm can also do much more. We can repel on specific axes, control how much is repeled, limit the repel range, etc. 

Let's start with another example that shows timeseries values of COVID-19 cases for selected European countries. The prepared data already contains the rank of the countries by the last date value. Let's load the data:


```stata
use "https://github.com/asjadnaqvi/stata-graphfunctions/blob/main/data/OWID_data2.dta?raw=true", clear
```

We create an advanced time series graph that has labels added to the end of each line in the same color as the line for easy reference:

```stata
levelsof ctry, local(lvls)
local i = 1

foreach x of local lvls {
	colorpalette tableau, nograph

	local lines `lines' (line ncsmooth date if ctry==`x', lc("`r(p`i')'"))
	local scatters `scatters'  (scatter ncsmooth date if date==last & ctry==`x',  mlabel(ctry) mcolor(none) mlabc("`r(p`i')'")) ///
	
	local ++i
}


twoway ///
	`lines' 	///
	`scatters' 	///
		, ///
		xtitle("") ytitle("New cases per million (smoothed)") ///
		legend(off) graphregion(margin(r+10))	///
		xsize(2) ysize(1)
```

And we get this graph where we see that some labels completely overlap with each other:

<img src="./figures/labrepel_timeseries_norepel.png" width="100%">


Here we can use the label repel algorithm on just the y-axis:

```stata
labrepel ncsmooth date if date==last, push(6) pull(0.1) mlabsize(1.8) seed(2026) label(country) direction(y) 	
```

Note that we also fix the seed since each run would give a different layout and it is good to control this. Otherwise we might get a layout we like but we won't know how to replicate it. We also displace the labels away from the x-axis manually:

```stata
replace _xcoord = _xcoord + 8
```

And we plot again:

```stata
local lines  
local scatters 

levelsof country, local(lvls)	
local i = 1

foreach x of local lvls {
	colorpalette tableau, nograph

	local lines `lines' (line ncsmooth date if country=="`x'", lc("`r(p`i')'"))
	
	local scatters `scatters'  (scatter _ycoord _xcoord if date==last & country=="`x'",  mlabel(ctry) mcolor(none) mlabc("`r(p`i')'")) ///
	
	local ++i
}

twoway ///
	`lines' 	///
	`scatters' 	///
	(pcspike ncsmooth date _ycoord _xcoord, lcolor(gs10) lw(0.1))	///
		, ///
		xtitle("") ytitle("New cases per million (smoothed)") ///
		legend(off) graphregion(margin(r+10))	///
		xsize(2) ysize(1)
```

which gives us a much more nicer looking figure:

<img src="./figures/labrepel_timeseries_repel.png" width="100%">



## catspline
*(v1.31: 06 Nov 2026)*

Generate smooth curves through coordinate points using the [Catmull-Rom algorithm](https://en.wikipedia.org/wiki/Centripetal_Catmull%E2%80%93Rom_spline).

Syntax:

```stata
catspline y x [if] [in], [ rho(num) n(int) close sort(varname) genx(newvar) geny(newvar) genid(newvar) genorder(newvar) replace ]
```

`rho()` ranges from 0 to 1.

Examples:

```stata
clear
set obs 6
set seed 2021

gen x = runiformint(1,5)
gen y = runiformint(1,5)


catspline y x

twoway ///
	(scatter y x) ///
	(line _y _x,  cmissing(n))
```

<img src="./figures/catspline1.png" width="75%">

We can also close the loop by adding the `close` option:

```stata
cap drop _id _x _y
catspline y x, close 

twoway ///
	(scatter y x) ///
	(line _y _x,  cmissing(n))
```

<img src="./figures/catspline2.png" width="75%">


The Stata [spider](https://github.com/asjadnaqvi/stata-spider) package uses this function. 

## arc
*(v1.5: 06 Nov 2026)*

Generate minor or major arc coordinates between two points. Use `swap` to switch orientation and `major` to select the major arc.

Syntax:

```stata
arc, x1(num) y1(num) x2(num) y2(num) [ radius(num) n(int) swap major reverse genx(newvar) geny(newvar) genid(newvar) genorder(newvar) dropbase replace append ]
```

Examples:


```stata
arc, y1(-2) x1(-4) y2(4) x2(2) rad(6) replace

twoway ///
	(scatteri -2 -4)  (scatteri 4 2) ///
	(scatteri `r(ycirc)' `r(xcirc)') ///
	(line _y _x)  ///
	, legend(order(1 "Point 1" 2 "Point 2" 3 "Circumcenter" 4 "Arc") pos(6) row(1)) ///
	xlabel(-10(2)10) ylabel(-10(2)10) aspect(1) xsize(1) ysize(1) ///
	title("Right of starting point - minor")
```

<img src="./figures/arc1.png" width="75%">

```stata
arc, y1(-2) x1(-4) y2(4) x2(2) rad(6) major replace		

twoway ///
	(scatteri -2 -4)  (scatteri 4 2) ///
	(scatteri `r(ycirc)' `r(xcirc)') ///
	(line _y _x)  ///
	, legend(order(1 "Point 1" 2 "Point 2" 3 "Circumcenter" 4 "Arc") pos(6) row(1)) ///
	xlabel(-10(2)10) ylabel(-10(2)10) aspect(1) xsize(1) ysize(1) ///
	title("Right of starting point - major")	
	
```

<img src="./figures/arc2.png" width="75%">

```stata
arc, y1(-2) x1(-4) y2(4) x2(2) rad(6) swap replace		

twoway ///
	(scatteri -2 -4)  (scatteri 4 2) ///
	(scatteri `r(ycirc)' `r(xcirc)') ///
	(line _y _x)  ///
	, legend(order(1 "Point 1" 2 "Point 2" 3 "Circumcenter" 4 "Arc") pos(6) row(1)) ///
	xlabel(-10(2)10) ylabel(-10(2)10) aspect(1) xsize(1) ysize(1) ///
	title("Left of starting point - minor")
```

<img src="./figures/arc3.png" width="75%">

```stata
arc, y1(-2) x1(-4) y2(4) x2(2) rad(6) swap major replace

twoway ///
	(scatteri -2 -4)  (scatteri 4 2) ///
	(scatteri `r(ycirc)' `r(xcirc)') ///
	(line _y _x)  ///
	, legend(order(1 "Point 1" 2 "Point 2" 3 "Circumcenter" 4 "Arc") pos(6) row(1)) ///
	xlabel(-10(2)10) ylabel(-10(2)10) aspect(1) xsize(1) ysize(1) ///
	title("Left of starting point - Major")
```

<img src="./figures/arc4.png" width="75%">


The Stata [geoflow](https://github.com/asjadnaqvi/stata-geoflow) package uses this function. 



## shapes
*(v1.5: 06 Nov 2026)*

Generate, transform, and measure shapes using the subcommands below. `shape` is an alias for `shapes`.

### shapes circle

Generate coordinates for a circle or a regular polygon; `n()` controls the number of points.

Syntax:

```stata
shapes circle, radius(num) [ x0(num) y0(num) n(int) rotate(degrees) genx(newvar) geny(newvar) genid(newvar) genorder(newvar) replace append ]
```


Examples:
```stata
shapes circle, replace

twoway /// 
		(connected _y _x, mlabel(_order)) ///
		, xsize(1) ysize(1) aspect(1)	///
		xlabel(-10 10) ylabel(-10 10)
```

<img src="./figures/circle1.png" width="75%">

```stata
shapes circle, n(6) replace


twoway /// 
		(connected _y _x, mlabel(_order)) ///
		, xsize(1) ysize(1) aspect(1)	///
		xlabel(-10 10) ylabel(-10 10)
```

<img src="./figures/circle2.png" width="75%">


```stata
shapes circle, n(6) rotate(30) replace

twoway /// 
		(connected _y _x, mlabel(_order)) ///
		, xsize(1) ysize(1) aspect(1)	///
		xlabel(-10 10) ylabel(-10 10)
```

<img src="./figures/circle3.png" width="75%">


```stata
shapes circle, rotate(45) rad(8) n(4) replace		

twoway /// 
		(connected _y _x, mlabel(_order)) ///
		, xsize(1) ysize(1) aspect(1)	///
		xlabel(-10 10) ylabel(-10 10)
```

<img src="./figures/circle4.png" width="75%">


```stata
shapes circle, n(100) replace	

twoway /// 
		(line _y _x) ///
		, xsize(1) ysize(1) aspect(1)	///
		xlabel(-10 10) ylabel(-10 10)
```

<img src="./figures/circle5.png" width="75%">


```stata
shapes circle,    	      n(8) replace
shapes circle, rotate(30) n(6) rad(8) append 
shapes circle, rotate(60) n(4) rad(3)  x0(1) y0(1) append

twoway (connected _y _x, cmissing(n)), aspect(1)
```

<img src="./figures/circle6.png" width="75%">

### shapes pie

Generate coordinates for a pie sector between two angles, optionally omitting the center point with `dropbase`.

Syntax:

```stata
shapes pie, radius(num) end(degrees) [ start(degrees) x0(num) y0(num) n(int) rotate(degrees) dropbase flip genx(newvar) geny(newvar) genid(newvar) genorder(newvar) replace append ]
```

Examples:
```stata
shapes pie, end(60) replace

twoway (area _y _x), xlabel(-10 10) ylabel(-10 10) xsize(1) ysize(1) aspect(1)
```

<img src="./figures/pie1.png" width="75%">


```stata
shapes pie, start(0) end(270) n(200) replace

twoway (area _y _x), xlabel(-10 10) ylabel(-10 10) xsize(1) ysize(1) aspect(1)
```

<img src="./figures/pie2.png" width="75%">

```stata
clear
shapes pie, start(0) end(45) ro(0)		rad(5) 	replace
shapes pie, start(0) end(45) ro(30) 	rad(6)  stack
shapes pie, start(0) end(45) ro(60) 	rad(7)  stack
shapes pie, start(0) end(45) ro(90) 	rad(8)  stack
shapes pie, start(0) end(45) ro(120) 	rad(9)  stack
shapes pie, start(0) end(45) ro(150) 	rad(10) stack


twoway (area _y _x, fcolor(%90) cmissing(n) nodropbase)	///
	, xlabel(-10 10) ylabel(-10 10) xsize(1) ysize(1) aspect(1)
```

<img src="./figures/pie3.png" width="75%">


without base:

```stata
shapes pie, start(0) end(230) rad(10) rotate(90) n(200) dropbase replace
shapes pie, start(0) end(230) rad(9)  rotate(90) n(200) dropbase append
shapes pie, start(0) end(200) rad(8)  rotate(90) n(200) dropbase append
shapes pie, start(0) end(180) rad(7)  rotate(90) n(200) dropbase append
shapes pie, start(0) end(160) rad(6)  rotate(90) n(200) dropbase append

twoway (line _y _x, cmissing(n) nodropbase)	///
	, xlabel(-10 10) ylabel(-10 10) xsize(1) ysize(1) aspect(1)
```

<img src="./figures/pie4.png" width="75%">

without base flipped direction:

```stata
shapes pie, start(0) end(350) rad(10) rotate(90) n(200) dropbase flip replace
shapes pie, start(0) end(150) rad(9)  rotate(90) n(200) dropbase flip append
shapes pie, start(0) end(130) rad(8)  rotate(90) n(200) dropbase flip append
shapes pie, start(0) end(80) rad(7)  rotate(90) n(200) dropbase flip append
shapes pie, start(0) end(60) rad(6)  rotate(90) n(200) dropbase flip append

twoway (line _y _x, cmissing(n) nodropbase)	///
	, xlabel(-10 10) ylabel(-10 10) xsize(1) ysize(1) aspect(1)
```

<img src="./figures/pie5.png" width="75%">


### shapes square

Generate coordinates for a square with a chosen side length, center, and rotation.

Syntax:

```stata
shapes square, [ length(num) x0(num) y0(num) rotate(degrees) genx(newvar) geny(newvar) genid(newvar) genorder(newvar) replace append ]
```

Examples:

```stata
shapes square, len(8) rotate(90) replace

twoway ///
	(area _y _x, nodropbase fcolor(%50))	///
	(scatter _y _x, mlab(_order))	///
		, ///
		legend(off) ///
		xlabel(-10(2)10) ylabel(-10(2)10) xsize(1) ysize(1) aspect(1)
```

<img src="./figures/square1.png" width="75%">


```stata
shapes square, x0(1) y0(1) len(10) rotate(40) replace
shapes square, x0(1) y0(1) len(9) rotate(30) append
shapes square, x0(1) y0(1) len(8) rotate(20) append
shapes square, x0(1) y0(1) len(7) rotate(10) append
shapes square, x0(1) y0(1) len(6) rotate(0)  append		


twoway ///
	(area _y _x, cmissing(n) nodropbase fcolor(%100) lw(0.1) lc(white))	///
		, ///
		legend(off) ///
		xlabel(-10(2)10) ylabel(-10(2)10) xsize(1) ysize(1) aspect(1)
```		

<img src="./figures/square2.png" width="75%">


### shapes translate

Move a shape horizontally and vertically by the offsets in `x()` and `y()`.

Syntax:

```stata
shapes translate y x [if] [in], [ x(num) y(num) genx(newvar) geny(newvar) replace ]
```

<img src="./figures/_translate.png" width="30%">


Move the object by `x(a)` and `y(b)` points:

$$ 
x = x + a
$$

$$
y = y + b
$$


### shapes dilate

Expand or reduce a shape uniformly about the origin using `factor()`.

Syntax:

```stata
shapes dilate y x [if] [in], [ factor(num) genx(newvar) geny(newvar) replace ]
```

<img src="./figures/_dilate.png" width="30%">


Expand or reduce the object by factor `factor(a)`:

$$ 
x = x \times a
$$

$$
y = y \times a
$$




### shapes stretch

Stretch a shape independently along the x and y axes using `x()` and `y()`.

Syntax:

```stata
shapes stretch y x [if] [in], [ x(num) y(num) replace ]
```

<img src="./figures/_stretch.png" width="30%">


Stretch the object by factors `x(a)` and `y(b)`:

$$ 
x = x \times (1 + a)
$$

$$
y = y \times (1 + b)
$$

### shapes rotate

Rotate a shape about the origin, a specified point, or its center; use `by()` for grouped shapes.

Syntax:

```stata
shapes rotate y x [if] [in], [ rotate(degrees) x0(num) y0(num) center by(varname) genx(newvar) geny(newvar) replace ]
```


<img src="./figures/_rotate.png" width="30%">


Rotate the shape by `rot(angle)` at points `x0(a)` and `y0(b)`:

$$ 
x = (x - a) \times cos(angle) - (y - b) \times sin(angle)
$$

$$
y = (x - a) \times sin(angle) + (y - b) \times cos(angle)
$$

By default $(a,b) = (0,0)$.


Let's generate a basic shape:

```stata
shapes square, x0( 5) y0(0) len(5) replace
shapes square, x0(-5) y0(0) len(5) append

twoway ///
	(area _y _x, cmissing(n) nodropbase fcolor(%80) lw(0.1) lc(white))	///
	(scatteri 0 0) ///
		, ///
		legend(off) ///
		xlabel(-10(2)10) ylabel(-10(2)10) xsize(1) ysize(1) aspect(1)	
```

<img src="./figures/rotate1.png" width="75%">



```stata
shapes rotate _y _x, rotate(30)


twoway ///
	(area _y _x, cmissing(n) nodropbase fcolor(%80) lw(0.1) lc(white))	///
	(area ynew  xnew, cmissing(n) nodropbase fcolor(%80) lw(0.1) lc(white))	///
	(scatteri 0 0) ///
		, ///
		legend(off) ///
		xlabel(-10(2)10) ylabel(-10(2)10) xsize(1) ysize(1) aspect(1)	
```

<img src="./figures/rotate2.png" width="75%">


```stata
shapes rotate _y _x, rotate(30) x0(5) y0(5) genx(xnew) geny(ynew)

twoway ///
	(area _y _x, cmissing(n) nodropbase fcolor(%80) lw(0.1) lc(white))	///
	(area ynew  xnew, cmissing(n) nodropbase fcolor(%80) lw(0.1) lc(white))	///
	(scatteri 0 0) ///
		, ///
		legend(off) ///
		xlabel(-10(2)10) ylabel(-10(2)10) xsize(1) ysize(1) aspect(1)	
```

<img src="./figures/rotate2.png" width="75%">


```stata
shapes rotate _y _x, rotate(60) center genx(xnew2) geny(ynew2)		

twoway ///
	(area _y _x, cmissing(n) nodropbase fcolor(%80) lw(0.1) lc(white))	///
	(area ynew2  xnew2, cmissing(n) nodropbase fcolor(%80) lw(0.1) lc(white))	///
	(scatteri 0 0) ///
		, ///
		legend(off) ///
		xlabel(-10(2)10) ylabel(-10(2)10) xsize(1) ysize(1) aspect(1)	
```

<img src="./figures/rotate3.png" width="75%">


```stata
shapes rotate _y _x, rotate(30) center by(_id) genx(xnew3) geny(ynew3)			
	
twoway ///
	(area _y _x, cmissing(n) nodropbase fcolor(%80) lw(0.1) lc(white))	///
	(area ynew3  xnew3, cmissing(n) nodropbase fcolor(%80) lw(0.1) lc(white))	///
	(scatteri 0 0) ///
		, ///
		legend(off) ///
		xlabel(-10(2)10) ylabel(-10(2)10) xsize(1) ysize(1) aspect(1)
```

<img src="./figures/rotate4.png" width="75%">


### shapes round

Replace sharp corners with rounded edges, controlled by `roundness()` and `factor()`.

Syntax:

```stata
shapes round y x [if] [in], roundness(num) [ n(int) factor(num) genx(newvar) geny(newvar) genid(newvar) genorder(newvar) gensegvar(newvar) replace append ]
```

<img src="./figures/_round.png" width="50%">

This command will generate rounded edges with radius `roundness()`. The size of the rounding is determined by `factor()`. 

NOTE: If `roundness()` is larger than the shape length, then usual edges might be drawn so calibrate carefully.

The option `factor(1)` implies that center point of the arc is the exact middle of the edges. A larger factor moves the point away from the minor arc making it less curvy. If rounding is done on figures a large number of edges, e.g. hexagon, octagon, or higher, then reducing the rounding might fit better with the figure. So calibrate this option also carefully.


This command will generate or overwrite five new variables: `_rx, _ry, _rid, _rorder, _segvar`, or their respective custom names.

Each shape with rounded edges is assigned an `_rid` that is carried forward from the original shape `_id`. The shape is split into two segment types: lines and arcs, which are identitied by the `_segvar` variable, and `_rorder` is the drawing order of each segment variable. The `_rid`, `_segvar`, and `_rorder` give a unique sort and order that needs to be respected to draw the shapes correctly.


TODO: Add examples.


### shapes area

Calculate absolute polygon areas in vertex order, optionally separately for each group in `by()`.

Syntax:

```stata
shapes area y x, [ by(varname) generate(newvar) replace ]
```

Examples:
```stata
clear
shapes pie, start(0) end(45) ro(0)		rad(5) 	replace
shapes pie, start(0) end(45) ro(30) 	rad(6)  stack
shapes pie, start(0) end(45) ro(60) 	rad(7)  stack
shapes pie, start(0) end(45) ro(90) 	rad(8)  stack
shapes pie, start(0) end(45) ro(120) 	rad(9)  stack
shapes pie, start(0) end(45) ro(150) 	rad(10) stack


twoway (area _y _x, fcolor(%90) cmissing(n) nodropbase)	///
	, xlabel(-10 10) ylabel(-10 10) xsize(1) ysize(1) aspect(1)
```

<img src="./figures/area1.png" width="75%">


Calculate the areas

```stata
shapes area _y _x, by(_id) 
```

Generate some ranking of areas and plot


```stata
xtile grps = _area, n(4)	

levelsof _id, local(lvls)

foreach x of local lvls {
	colorpalette reds, nograph
	local myarea `myarea' (area _y _x if _id==`x', fcolor("`r(p`x')'%90") lc("`r(p`x')'") cmissing(n) nodropbase)	
}



twoway ///
	`myarea'	///
	, ///
		xlabel(-10 10) ylabel(-10 10) ///
		legend(off) ///
		xsize(1) ysize(1) aspect(1)
```


<img src="./figures/area2.png" width="75%">

## radscatter
*(v1.1: 06 Nov 2026)*

Generate evenly spaced radial coordinates, optionally scaling their distances from the center by a numeric variable.

Syntax:

```stata
radscatter [ numvar ] [if] [in], [ start(degrees) end(degrees) center rotate(degrees) radius(num) flip displace(num) genx(newvar) geny(newvar) genid(newvar) genangle(newvar) genheight(newvar) replace ]
```

If `radscatter <variable>` is specified, its values are normalized by the selected sample maximum and scaled by `radius()`. The `displace()` option shifts the radial distances by the specified amount.

If the heights are expected to stay exactly the same for all the points determined by `radius()` and `displace()`, then just specify `radscatter if !missing(<var>), <options>`.

Prepare the data

```stata
use "https://github.com/asjadnaqvi/stata-graphfunctions/blob/main/data/demo_r_pjangrp3_clean.dta?raw=true", clear

ren y2023 pop
keep if nuts0=="CH"		
collapse (sum) pop, by(nuts2 nuts2_label) 
gsort -pop    	
gen group = _n  
```


```stata
radscatter if !missing(pop), replace
twoway (scatter _rady _radx, mlabel(nuts2_label)), aspect(1)
```

<img src="./figures/radscatter1.png" width="75%">

```stata
radscatter pop, replace
twoway (scatter _rady _radx, mlabel(nuts2_label)), aspect(1)
```

<img src="./figures/radscatter2.png" width="75%">

```stata
radscatter pop, replace labangle


levelsof _radid, local(lvls)

foreach x of local lvls {
	summ _labangle if _radid==`x', meanonly
	local myscatter `myscatter' (scatter _rady _radx if _radid==`x', mlabel(nuts2_label) mlabangle(`r(mean)') mlabpos(0))
}

twoway ///
	`myscatter' ///
	, aspect(1) legend(off) xlabel(-6(2)6) ylabel(-6(2)6) xsize(1) ysize(1)
```

<img src="./figures/radscatter3.png" width="75%">


Use a custom range:

```stata
radscatter  if !missing(pop), replace start(0) end(90) 
twoway (scatter _rady _radx, mlabel(_radid) ), aspect(1) xsize(1) ysize(1) xlabel(0(1)5) ylabel(0(1)5)
```
<img src="./figures/radscatter4.png" width="75%">


Center the points on the arcs:

```stata
radscatter  if !missing(pop), replace start(0) end(90) center 
twoway (scatter _rady _radx, mlabel(_radid) ), aspect(1) xsize(1) ysize(1) xlabel(0(1)5) ylabel(0(1)5)
```

<img src="./figures/radscatter5.png" width="75%">


Let's combine `shapes pie` + `radscatter`, to generate a script that one can also easily adapt:

```stata
cap drop _x _y _id _order	

// predefine the angle
local maxangle = 90
local maxradius = 5
	
levelsof nuts2
local items = `r(r)'
					
summ pop, meanonly
local mymax = r(max)	

local size = `maxangle' / `items'	

local shift = 0
	
forval i = 1/`items' {
	
	summ pop if group==`i', meanonly
	local factor = (r(max) / `mymax') * `maxradius'
	 			
	shapes pie, start(0) end(`size') rotate(`shift') n(30) rad(`factor') append

	local shift = `shift' + `size' 
}
									
								
radscatter  pop if !missing(pop), replace start(0) end(`maxangle') radius(`maxradius') center displace(0.2)									
												
twoway ///
	(area _y _x, cmissing(no) nodropbase fcolor(%30))	///
	(scatter _rady _radx, mlabel(_radid))	///
	, ///
	legend(off)	///
	xsize(1) ysize(1) aspect(1)		///			
		xlabel(0 5) ylabel(0 5) ///
			xscale(off) yscale(off)	///
			xlabel(, nogrid) ylabel(, nogrid) 	
```


<img src="./figures/radscatter6.png" width="75%">


## Examples



### Example 1: Custom radial bar plot with rounded edges and polar labels.

This example was showcased in the Stata Switzerland 2025 conference (Bern, 21 Nov 2025).

Load cleaned regional population file from Eurostat: 

```stata
use "https://github.com/asjadnaqvi/stata-graphfunctions/blob/main/data/demo_r_pjangrp3_clean.dta?raw=true", clear

ren y2023 pop
keep if nuts0=="CH"		// Keep Switzerland
collapse (sum) pop, by(nuts2 nuts2_label) // keep NUTS2 regions 
gsort -pop    	// reserve sort on population
gen group = _n  // generate order variable
```

For each group generate a square of length 10, whose bottom-left point is at the origin (default):

```stata
levelsof nuts2
local items = `r(r)'

local i = 1

while `i' <= `items' {
	shapes square, len(10) append
	local ++i
}
```

Plot and check:

```stata
twoway ///
	(area _y _x, cmissing(n) nodropbase fcolor(%80) lw(0.1) lc(white))	///
	(scatteri 0 0) ///
		, ///
		legend(off) ///
		xsize(1) ysize(1) aspect(1)		
```

<img src="./figures/example1_1.png" width="75%">

Let's now stretch each square based on the population size:


```stata
summ pop, meanonly
local mymax = r(max)	

levelsof nuts2
local items = `r(r)'
	
forval i = 1/`items' {
	summ pop if group==`i', meanonly
	local factor = r(max) / `mymax'
	shapes stretch _y _x  if _id==`i', y(0.2) x(`factor') replace
}
```

and plot it again:

```stata
twoway ///
	(area _y _x, cmissing(n) nodropbase fcolor(%30) lw(0.1) lc(black))	///
		, ///
		legend(off) ///
		xline(0) yline(0) ///
		xlabel(-10 10) ylabel(-10 10) ///
		xsize(1) ysize(1) aspect(1)
```

<img src="./figures/example1_2.png" width="75%">


We can also move these blocks down by one point to center on the x-axis:

```stata
shapes translate _y _x, y(-1) replace	
```

We can also check this:

```stata
twoway ///
	(area _y _x, cmissing(n) nodropbase fcolor(%30) lw(0.1) lc(black))	///
		, ///
		legend(off) ///
		xline(0) yline(0) ///
		xlabel(-10 10) ylabel(-10 10) ///
		xsize(1) ysize(1) aspect(1)
```

<img src="./figures/example1_3.png" width="75%">


We can now rotate and distribute the shapes on a circle:

```stata
levelsof nuts2
local items = `r(r)'	
	
forval i = 1/`items' {	
	local angle = (`i' - 1) / `items' * 360
	shapes rotate _y _x if _id==`i', rotate(`angle') replace
}	
``` 

Let's see what it looks like:

```stata
twoway ///
	(area _y _x, cmissing(n) nodropbase fcolor(%30) lw(0.1) lc(black))	///
		, ///
		legend(off) ///
		xline(0) yline(0) ///
		xlabel(-10 10) ylabel(-10 10) ///
		xsize(1) ysize(1) aspect(1)
```

<img src="./figures/example1_4.png" width="75%">



We can now round the edges:

```stata
levelsof nuts2
local items = `r(r)'	

forval i = 1/`items' {
	shapes round _y _x if _id==`i', r(0.5) n(20) append
}	
```

```stata
twoway ///
	(area _ry _rx , cmissing(no) nodropbase fcolor(%40) lw(0.1) lc(black))	///
		, ///
		legend(off) ///
		xline(0) yline(0) ///
		xlabel(-10 10) ylabel(-10 10) ///
		xsize(1) ysize(1) aspect(1)	
```

<img src="./figures/example1_5.png" width="75%">


Let's add some colors:

```stata
levelsof group, local(lvls)
local items = `r(r)'

foreach x of local lvls {
	
	colorpalette CET L20, nograph n(`items') reverse
	
	local myarea `myarea' (area _ry _rx if _rid==`x', cmissing(no) nodropbase fi(100) fcolor("`r(p`x')'%80") lw(0.1) lc(black))
		
}


twoway ///
	`myarea'	///
		, ///
		legend(off) ///
		xlabel(-10 10) ylabel(-10 10) ///
			xscale(off) yscale(off)	///
			xlabel(, nogrid) ylabel(, nogrid) ///
				xsize(1) ysize(1) aspect(1)		
```

<img src="./figures/example1_6.png" width="75%">


Which gives us a neat figure. But labels are missing. Since we don't want users to struggle with polar coordinates, we can use `radscatter` to generate the points:

```stata
radscatter pop, replace labangle rad(10) displace(2)
```

The option labangle gives us the angle that allows us to align the label to the ray from the original. Let's add this to our plot:

```stata
		
levelsof group, local(lvls)
local items = `r(r)'

foreach x of local lvls {
	
	colorpalette CET L20, nograph n(`items') reverse
		
	local myarea `myarea' (area _ry _rx if _rid==`x', cmissing(no) nodropbase fi(100) fcolor("`r(p`x')'%80") lw(0.1) lc(black))
	
	summ _labangle if _radid==`x', meanonly
	local myscatter `myscatter' (scatter _rady _radx if _radid==`x', mcolor(none) mlabel(nuts2_label) mlabangle(`r(mean)') mlabpos(0) mlabsize(2))
	
}


twoway ///
	`myarea'	///
	`myscatter' ///
		, ///
		legend(off) ///
		xlabel(-12 12) ylabel(-12 12) ///
		xsize(1) ysize(1) aspect(1)		///
			xscale(off) yscale(off)	///
			xlabel(, nogrid) ylabel(, nogrid) 
```

<img src="./figures/example1_7.png" width="75%">



We can of course get rid of all the intermediate plots and do all the calculations and just plots the final figure. Or we can even create our own program that generate this plot type.


### Example 2: Custom pie graph

This example was showcased in the Stata Switzerland 2025 conference (Bern, 21 Nov 2025).


Prepare the data (as above):


```stata
use "https://github.com/asjadnaqvi/stata-graphfunctions/blob/main/data/demo_r_pjangrp3_clean.dta?raw=true", clear

ren y2023 pop
keep if nuts0=="CH"		// Keep Switzerland
collapse (sum) pop, by(nuts2 nuts2_label) // keep NUTS2 regions 
gsort -pop    	// reserve sort on population
gen group = _n  // generate order variable
```


Let's generate a pie for each NUTS2 where each pie has a fixed angle but the height is normalized to the `pop` variable and rotate by a certain angle:

```stata		
levelsof nuts2
local items = `r(r)'
						
summ pop, meanonly
local mymax = r(max)	
	
local shift = 0
	
forval i = 1/`items' {
	
	summ pop if group==`i', meanonly
	local factor = (r(max) / `mymax') * 10
	 			
	shapes pie, start(0) end(60) rotate(`shift') n(30) rad(`factor') append

	local _range = 270
		
	local shift = `shift' + `_range' / `=`items' - 1'
	
}
```

Test the plot:

```stata
twoway (area _y _x, cmissing(no) nodropbase fcolor(%30))	///
	, ///
	xsize(1) ysize(1) aspect(1)		///			
		xlabel(-10 10) ylabel(-10 10) ///
			xscale(off) yscale(off)	///
			xlabel(, nogrid) ylabel(, nogrid) 
```

<img src="./figures/example2_1.png" width="75%">


Let's make it nicer:

```stata
local myarea

levelsof _id, local(lvls) 
local items = `r(r)'

foreach x of local lvls {
	colorpalette CET L20, nograph n(`items')
	local myarea `myarea' (area _y _x if _id==`x', cmissing(no) nodropbase fi(100) fcolor("`r(p`x')'%100") lw(0.1) lc(black))
		
}
			
			
twoway `myarea'	///
	, ///
	legend(off)	///
	xsize(1) ysize(1) aspect(1)		///			
		xlabel(-10 10) ylabel(-10 10) ///
			xscale(off) yscale(off)	///
			xlabel(, nogrid) ylabel(, nogrid) 
			
```

<img src="./figures/example2_2.png" width="75%">


Let modify and add scatter points:

```stata
cap drop _x _y _id _order	

// predefine the angle
local maxangle = 270
local maxradius = 5
	
levelsof nuts2
local items = `r(r)'
					
summ pop, meanonly
local mymax = r(max)	

local size = `maxangle' / `items'	

local shift = 0
	
forval i = 1/`items' {
	
	summ pop if group==`i', meanonly
	local factor = (r(max) / `mymax') * `maxradius'
	 			
	shapes pie, start(0) end(`size') rotate(`shift') n(30) rad(`factor') append

	local shift = `shift' + `size' 
}
									
								
radscatter  pop if !missing(pop), replace start(0) end(`maxangle') radius(`maxradius') center displace(0.3)	labangle								
			
replace _labangle = _labangle + 90	if _radx < 0		
replace _labangle = _labangle - 90	if _radx >= 0
			
local myarea
local myscatter

levelsof _id, local(lvls) 
local items = `r(r)'

foreach x of local lvls {
	colorpalette CET L19, nograph n(`items') reverse
	local myarea `myarea' (area _y _x if _id==`x', cmissing(no) nodropbase fi(100) fcolor("`r(p`x')'%100") lw(0.1) lc(black))
	
	summ _labangle if _radid==`x', meanonly
	local myscatter `myscatter' (scatter _rady _radx if _radid==`x', mcolor(none) mlabel(nuts2_label) mlabangle(`r(mean)') mlabpos(0) mlabsize(2))
	
		
}
			
			
twoway ///
	`myarea'	///
	`myscatter'	///
	, ///
	legend(off)	///
	xsize(1) ysize(1) aspect(1)		///			
		xlabel(-5 5) ylabel(-5 5) ///
			xscale(off) yscale(off)	///
			xlabel(, nogrid) ylabel(, nogrid) 
```

<img src="./figures/example2_3.png" width="75%">



### Example 3: Custom radial race plot

Prepare the data as above:

```stata
use "https://github.com/asjadnaqvi/stata-graphfunctions/blob/main/data/demo_r_pjangrp3_clean.dta?raw=true", clear

ren y2023 pop
keep if nuts0=="CH"		// Keep Switzerland
collapse (sum) pop, by(nuts2 nuts2_label) // keep NUTS2 regions 
gsort -pop    	// reserve sort on population
gen group = _n  // generate order variable
```

Now we generate arcs whose radii decrease in size by a value of one. The maximum length of the arcs is capped till the 3rd quadrant, or 270 degrees:


```stata
summ pop, meanonly
local mymax = r(max)	
	

levelsof nuts2
local items = `r(r)'

	
forval i = 1/`items' {
	
	summ pop if group==`i', meanonly
	local factor = (r(max) / `mymax') * 270
	
	local myradius = `items' + 5 - `i' 
	
	shapes pie, start(0) end(`factor') n(50) rad(`myradius') append dropbase flip rotate(90)

}
```

Test what we have:

```stata
twoway (line _y _x, cmissing(no) nodropbase fcolor(%30))	///
	, xsize(1) ysize(1) aspect(1)					
```

<img src="./figures/example3_1.png" width="75%">


Add scatter points at the starting line:

```stata
levelsof group, local(lvls) 
local items = `r(r)'
		
cap drop _sy _sx
gen _sy = `items' + 5 - group 	if !missing(group)
gen _sx = -0.2 					if !missing(group)

cap drop _mylab
gen _mylab = nuts2_label + " (" + string(pop, "%15.0fc") + ")" if !missing(group)
```

Add colors and labels:

```stata
summ pop, meanonly
local mymax = r(max)	

levelsof _id, local(lvls) 
local items = `r(r)'

foreach x of local lvls {
	
	summ pop if group==`x', meanonly
	local mylwid = (r(max) / `mymax') * 0.7 + 0.3
	
	colorpalette CET L06, nograph n(`items') 
	local mylines `mylines' (line _y _x if _id==`x', cmissing(no) nodropbase lcolor("`r(p`x')'%100") lw(`mylwid') )
		
}
			
			
twoway ///
	`mylines'	///
	(scatter _sy _sx, mlabel(_mylab) mlabpos(9) mcolor(none) mlabsize(1.8) ) ///
	, ///
	legend(off)	///
	xsize(1) ysize(1) aspect(1)		///			
		xlabel(-10 10) ylabel(-10 10) ///
			xscale(off) yscale(off)	///
			xlabel(, nogrid) ylabel(, nogrid) 
						
```

<img src="./figures/example3_2.png" width="75%">


### Example 4: Transformed shapes

Prepare the data as above:


```stata
use "https://github.com/asjadnaqvi/stata-graphfunctions/blob/main/data/demo_r_pjangrp3_clean.dta?raw=true", clear

ren y2023 pop
keep if nuts0=="CH"		// Keep Switzerland
collapse (sum) pop, by(nuts2 nuts2_label) // keep NUTS2 regions 
gsort -pop    	// reserve sort on population
gen group = _n  // generate order variable
```

Generate hexagons that are have radius normalized by the population:

```stata
levelsof nuts2
local items = `r(N)'

local myrotate = 0					
					
summ pop, meanonly
local mymax = r(max)	
	

forval i = 1/`items' {
	summ pop if group==`i', meanonly
	local factor = (r(max) / `mymax') * 10
	
	shapes circle, rad(`factor') n(6) rotate(`myrotate')  append
}
```

Plot and check:


```stata
twoway (area _y _x, cmissing(no) nodropbase fcolor(%30))	///
	, xsize(1) ysize(1) aspect(1)
```

<img src="./figures/example4_1.png" width="75%">


Add colors:

```stata
local myarea
levelsof group, local(lvls) 
local items = `r(N)'

foreach x of local lvls {
		colorpalette CET L20, nograph  n(`items')
		
		local myarea `myarea' (area _y _x if _id==`x', cmissing(no) nodropbase fi(100) fcolor("`r(p`x')'%100") lw(0.1) lc(white))
}
			
				
twoway `myarea'	///
	, legend(off)	///
	xsize(1) ysize(1) aspect(1)		///			
		xlabel(-10 10) ylabel(-10 10) ///
			xscale(off) yscale(off)	///
			xlabel(, nogrid) ylabel(, nogrid) 
```

<img src="./figures/example4_2.png" width="75%">


Let's displace these shapes away from the origin, and rotate (or pivot) them on the origin:

```
levelsof _id, local(lvls)

local myrot = 0

foreach x of local lvls {
	
	shapes translate _y _x if _id==`x', x(15) replace
	
	shapes rotate _y _x if _id==`x', rotate(`myrot') replace
	
	local myrot = `myrot' + 20	
}
```

And test the plot:

```stata
local myarea
levelsof group, local(lvls) 
local items = `r(N)'


foreach x of local lvls {
		colorpalette CET L20, nograph  n(`items')
		
		local myarea `myarea' (area _y _x if _id==`x', cmissing(no) nodropbase fi(100) fcolor("`r(p`x')'%100") lw(0.1) lc(white))
}
			
			
twoway `myarea'	///
	, legend(off)	///
	xsize(1) ysize(1) aspect(1)		///			
		xlabel(-20 30) ylabel(-20 30) ///
			xscale(off) yscale(off)	///
			xlabel(, nogrid) ylabel(, nogrid) 	
```

<img src="./figures/example4_3.png" width="75%">


Let's round the edges as well:

```stata
levelsof _id, local(lvls)

foreach x of local lvls {
	shapes round _y _x if _id==`x', round(1) n(20) factor(1.2) append	
}
```

Generate the scatter points and plot the figure:

```stata
// specifying it here manually in case the code is run separate blocks
// this value should equal the final one specified in the loop above

local myrot = 175 

radscatter if !missing(pop), replace radius(25) end(`myrot') labangle


local myarea
local myscatter

levelsof _rid, local(lvls) 
local items = `r(r)'


foreach x of local lvls {
		colorpalette matplotlib spring, nograph  n(`items') reverse
		
		local myarea `myarea' (area _ry _rx if _rid==`x', cmissing(no) nodropbase fi(100) fcolor("`r(p`x')'%100") lw(0.1) lc(gs4))
		
	summ _labangle if _radid==`x', meanonly
	local myscatter `myscatter' (scatter _rady _radx if _radid==`x', mcolor(none) mlabel(nuts2_label) mlabangle(`r(mean)') mlabpos(0) mlabsize(1.8))
			
		
}
			

twoway ///
	`myarea'	///
	`myscatter'	///
	, legend(off)	///
	xsize(1) ysize(1) aspect(1)		///			
		xlabel(-26 26) ylabel(-26 26) ///
			xscale(off) yscale(off)	///
			xlabel(, nogrid) ylabel(, nogrid) 
```

<img src="./figures/example4_4.png" width="75%">



## Feedback

Please open an [issue](https://github.com/asjadnaqvi/stata-graphfunctions/issues) to report errors, feature enhancements, and/or other requests.


## Change log


**v1.8 (06 Nov 2026)**
- Added `isoline` v1.1 for contour line segments and filled depth-band polygons.
- Supports IDW and nearest-neighbor interpolation, IDW distance power, Gaussian smoothing, custom contour levels, and grid resolution.
- Standardized every command on Stata 15; bumped individual command versions by 0.1.
- `labsplit` v1.3 respects sample restrictions and fixes strict Unicode wrapping and positional word splitting.
- `arc` v1.5 rejects invalid geometry before changing data and allocates separator rows correctly.
- `shapes` and the `shape` alias are v1.5: fixed polygon areas, custom square/round output names, grouped rotation, and padding allocation; unknown subcommands now report errors.
- `radscatter` v1.1 fixes sample-relative angles and normalization, centered sectors, and `genheight()`.
- `catspline` v1.31 rejects duplicate adjacent control points before replacing output.
- `labrepel` v1.1 applies `seed()`, honors `nodetail`, validates numeric parameters and limits, and reports its command version correctly.


**v1.7 (08 Mar 2026)**
- Added new command `labrepel` v1.0 for force-directed label repulsion in crowded plots.
- `arc` updated to v1.4 with `reverse` option, improved tolerance checks, and bug fixes.
- `labsplit` updated to v1.2 with `replace` support and `n()` as an alias for `wrap()`.
- `catspline` updated to v1.21 with `_id` handling fixes and marksample-related corrections.
- Several bug fixes.


**v1.6 (19 Nov 2025)**
- `shapes` updated to v1.4 to include better options for `shapes square`, `shapes pie`, `shapes cirle`, and `shapes rotate`. New commands include `shapes translate`, `shapes dilate`, `shapes stretch`, `shapes round`.
- `arc` updated with better options. `dropbase` added to ensure continuity across stacked arcs.
- New command `radscatter` added.
- Major rehaul of base routines, various bug fixes, better scripts that stack variables.


**v1.52 (18 Feb 2025)**
- `catspline` now generate the stated number of points.
- `catspline` now respects `if/in` conditions.
- Minor corrections and bug fixes.

**v1.51 (28 Nov 2024)**
- Fixed `catspline` to correct generate splines. Added options to replace variables. Change in routine to make it more efficient in computations.
- Added `replace`, `append` to `arc`. Various bug fixes.
- Added `append` as a substitute for `stack` in `shapes`. 
- Added `square` in `shapes.

**v1.5 (05 Nov 2024)**
- `shapes square` added for squares. Note that `shapes circle, n(4)` also returns a square but here we define the center-to-corner length using the radius, where as `shapes square` generates a side with a predefined length. Hence the area of `shapes circle, n(4) rad(5)` > `shapes square, len(5)`.
- `shapes rotate` added for generation rotations at specific points or center of shapes. Note that this is a more advanced rotation than what each individual function provides.
- `shapes area` added for calculating the areas (currently in undefined units) using [Meister's shoelace formula](https://en.wikipedia.org/wiki/Shoelace_formula). 
- Option `append` added as a substitute for `stack`. This is more in line with standard Stata syntax.
- Option `flip` added to change the drawing direction. This flips from counter-clockwise (Stata default) to clockwise.
- Better information added for rotations, orientations, and starting points.
- Cleanup of helpfiles.

**v1.4 (15 Oct 2024)**
- `shapes` is now also mirrored as `shape`.
- `shape circle` updated, and `shape pie` added.
- In `shapes`, users can now also define an origin using `x0()` and `y0()` options.
- More controls and checks.

**v1.3 (13 Oct 2024)**
- `shapes` added. Minor fixes to index tracking.
- `arc` bug fixes plus code cleanup.

**v1.2 (08 Oct 2024)**
- `arc` added.
- Bug fixes in `labsplit`.
- Additional checks in programs.

**v1.1 (04 Oct 2024)**
- `catspline` added.

**v1.0 (28 Sep 2024)**
- `labsplit` added.
- Public release.
