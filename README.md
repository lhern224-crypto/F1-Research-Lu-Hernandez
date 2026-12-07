# Sprint weekends and the main race: Formula 1, 2025

Final project for **INFO 610: Introduction to Statistics**, School of Information, Pratt Institute (Fall 2026).
Author: Lu Hernández

## Research question

How does tyre usage during the Sprint affect the performance of F1 cars in the main race?

## How to reproduce

Requirements:

- R 4.6.1
- R packages: `tidyverse` (2.0.0), `f1dataR` (2.0.1), `reticulate`
- Python with the `fastf1` package in a virtual environment called `f1dataR_env`. f1dataR can create it:

```r
f1dataR::setup_fastf1(envname = "f1dataR_env", new_env = TRUE)
```

Then run `Final Project F1 Lu Hernandez.R` from top to bottom. The first run downloads the 2025 season into a local `f1_cache` folder (about 2.5 GB) and takes several minutes. After that the data loads from the cache.

## Course requirements

The poster follows the INFO 610 guidelines for the final research poster:

- Size: standard academic landscape, 42 × 28 in, for the 42-inch roll printer at the PMC 5th floor print shop
- Format: PDF at the final size, images at 300 dpi or more
- Submission: 48 hours before printing

## Repository contents

| File | Description |
|---|---|
| `Final Project F1 Lu Hernandez.R` | Full analysis: data download, cleaning, descriptive statistics, models |
| `Lu_Hernandez_poster_intro_601.pdf` | Final poster, 42 × 28 in |
| `poster.ai` | Poster source file (Adobe Illustrator), text converted to vectors |
| `poster copia sin vectorizar.ai` | Poster source file with editable text |
| `Rplot01.pdf` | Boxplot of positions gained, with and without the Sprint, exported from R |
| `Rplot02.pdf` | Scatter plot of starting grid position vs positions gained, with a linear fit for each group, exported from R |
| `research/research-design.pdf` | Initial research design: question, context and hypothesis |
| `research/methodology.pdf` | Initial methodology: data sources, variables and planned analysis |

## References

Casanova, S., & Bulsink, P. (2025). *f1dataR: Access Formula 1 data* (Version 2.0.1) [R package]. https://CRAN.R-project.org/package=f1dataR

Jolpica. (n.d.). *Jolpica-F1 API* [Computer software]. GitHub. https://github.com/jolpica/jolpica-f1

macrovector. (n.d.). *Tires realistic set* [Vector illustration]. Magnific. https://www.magnific.com/free-vector/tires-realistic-set_26763454.htm

R Core Team. (2026). *R: A language and environment for statistical computing* (Version 4.6.1) [Computer software]. R Foundation for Statistical Computing. https://www.R-project.org/

theOehrly. (n.d.). *FastF1* [Computer software]. GitHub. https://github.com/theOehrly/Fast-F1

## Credits

Tire illustration: macrovector (n.d.), *Tires realistic set* [Vector illustration], Magnific. Designed by Magnific (https://www.magnific.com).

Formula 1 data belongs to Formula One Management. This is a student project and is not affiliated with Formula 1, Jolpica or FastF1.
