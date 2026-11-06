{smcl}
{* 06Nov2026}{...}
{hi:help catspline}{...}
{right:{browse "https://github.com/asjadnaqvi/stata-graphfunctions":graphfunctions (GitHub)}}

{hline}

{it:(back to {stata help graphfunctions})}

{title:catspline}: {it:A program for generating {browse "https://en.wikipedia.org/wiki/Centripetal_Catmull%E2%80%93Rom_spline":Catmull-Rom splines}.}

The program inputs two numeric variables and outputs four variables ({it:_id, _order, _x, _y}).



{marker syntax}{title:Syntax}

{p 8 15 2}
{cmd:catspline} {it:y x} {ifin}, {opt [} {opt rho(num [0,1])} {opt n(int)} {opt close} {opt sort(var)} {opt genx(name)} {opt geny(name)} {opt genid(name)} {opt genorder(name)} {opt replace} {opt ]}


{synoptset 36 tabbed}{...}
{synopthdr}
{synoptline}

{p2coldent : {opt catspline} y x}Input a coordinate pair.{p_end}

{p2coldent : {opt rho(num)}}Smoothing parameter bounded between 0 and 1. Default is {opt rho(0.5)}.{p_end}

{p2coldent : {opt n(int)}}Number of points to generate for each spline; at least 5. Default is {opt n(40)}.{p_end}

{p2coldent : {opt sort(var)}}Sort the drawing order defined by the {opt sort()} variable.{p_end}

{p2coldent : {opt close}}Close the loop between the starting and the ending points.{p_end}

{p2coldent : {opt genx(str)}, {opt geny(str)}}Custom names for the {cmd:_x} and {cmd:_y} variables.{p_end}

{p2coldent : {opt genorder(str)}}Custom name for the {cmd:_order} variable.{p_end}

{p2coldent : {opt genid(str)}}Custom name for the {cmd:_id} variable.{p_end}

{p2coldent : {opt replace}}Replace the variables.{p_end}

{synoptline}
{p2colreset}{...}


{title:Examples}

Generate data:
{stata clear}
{stata set obs 5}
{stata set seed 2021}
{stata gen x = runiformint(1,5)}
{stata gen y = runiformint(1,5)}

Run the program:
{stata catspline y x, close rho(0.4)}

Plot the data:
{stata twoway (scatter y x) (line _y _x,  cmissing(n))}
	
More examples on {browse "https://github.com/asjadnaqvi/stata-graphfunctions":GitHub}.


{title:Package details}

Version      : {bf:catspline} v1.31 in {stata help graphfunctions:graphfunctions}
This release : 06 Nov 2026
First release: 04 Oct 2024
Repository   : {browse "https://github.com/asjadnaqvi/stata-graphfunctions":GitHub}
Keywords     : Stata, graph, splines, catmull rom function
License      : {browse "https://opensource.org/licenses/MIT":MIT}

Author       : {browse "https://github.com/asjadnaqvi":Asjad Naqvi}
E-mail       : asjadnaqvi@gmail.com
Twitter/X    : {browse "https://x.com/AsjadNaqvi":@AsjadNaqvi}


{title:Feedback}

Please submit bugs, errors, feature requests on {browse "https://github.com/asjadnaqvi/stata-graphfunctions/issues":GitHub} by opening a new issue.


{title:Citation guidelines}

Visit {browse "https://ideas.repec.org/c/boc/bocode/s459379.html"} for the official SSC citation. 
Please note that the GitHub version might be newer than the SSC version.


{title:Other packages}

{psee}
    {helpb arcplot}, {helpb alluvial}, {helpb bimap}, {helpb bumparea}, {helpb bumpline}, {helpb circlebar}, {helpb circlepack}, {helpb clipgeo}, {helpb delaunay}, {helpb graphfunctions}, {helpb joyplot}, 
	{helpb marimekko}, {helpb polarspike}, {helpb sankey}, {helpb schemepack}, {helpb spider}, {helpb splinefit}, {helpb streamplot}, {helpb sunburst}, {helpb ternary}, {helpb treecluster}, {helpb treemap}, {helpb trimap}, {helpb waffle}

or visit {browse "https://github.com/asjadnaqvi":GitHub}.


