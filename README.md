# Python for Machine Learning: Learning Guide

Level: beginner · Goal: machine learning · Time: 10+ hrs/week (~16 weeks)

For complete environment startup and troubleshooting steps, see [guide.md](guide.md).
For the local notebook testing web interface and its architecture, see
[test-guide.md](test-guide.md).

## Moving to Ubuntu

Install Python's virtual environment support and Git:

```bash
sudo apt update
sudo apt install python3 python3-venv git
```

Clone the repository, then create a fresh virtual environment using the setup
steps below:

```bash
git clone https://github.com/gpad1234/python-guide-data-science.git
cd python-guide-data-science
```

If you already have the repository on Ubuntu, change into its directory instead
and pull the latest changes. The `.venv` directory is ignored by Git and must
be recreated on Ubuntu; do not copy it from macOS. Separately transfer any
local notebook changes or files that have not been committed and pushed.

Installing packages requires internet access. Notebooks using
`sns.load_dataset("titanic")` also need internet access the first time they
download the dataset.

## Setup
```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
jupyter lab
```

## Roadmap
| Weeks | Topic | Notebook | Outcome |
|---|---|---|---|
| 1-2 | Python fundamentals | `01_python_basics.ipynb` | Functions, loops, lists/dicts, files |
| 3-4 | NumPy and pandas | `02_numpy_pandas.ipynb` | Load, clean, group, and join data |
| 5-6 | Visualization and EDA | `03_visualization.ipynb` | Explore a dataset with matplotlib/seaborn |
| 7-8 | Stats and probability | (Khan Academy / StatQuest) | Distributions, hypothesis tests, correlation |
| 9-12 | ML with scikit-learn | `04_first_ml_model.ipynb` | Train/test split, regression, classification, cross-validation, metrics |
| 13-14 | Feature engineering, pipelines, tuning | build on notebook 04 | Reusable `Pipeline`, `GridSearchCV` |
| 15-16 | Capstone project | your own | End-to-end project on a Kaggle/UCI dataset, published on GitHub |
| After | Deep learning | PyTorch tutorials | Neural nets |

### Weeks 5-8 learning plan

**Week 5: Exploratory visualization**
- Revisit `03_visualization.ipynb`.
- Build histograms, box plots, bar charts, scatter plots, and correlation heatmaps.
- Pair every chart with a short written interpretation.

**Week 6: EDA mini-project**
- Complete `06_eda_mini_project.ipynb`.
- Choose a dataset from seaborn or pandas.
- Document missing values, distributions, outliers, category counts, and relationships.
- Finish with a 5-7 point findings report and three plots that support it.

**Week 7: Descriptive statistics and probability**
- Complete `07_descriptive_probability.ipynb`.
- Practice mean, median, variance, standard deviation, percentiles, distributions, and correlations.
- Explain the difference between a population and a sample.

**Week 8: Statistical inference**
- Complete `08_statistical_inference.ipynb`.
- Practice confidence intervals and hypothesis tests.
- Compare groups with a t-test and measure an association with correlation.
- Do not claim causation from an observational comparison.

## Weekly rhythm (10 hrs)
- 4 hrs: study/tutorial
- 4 hrs: hands-on exercises
- 2 hrs: mini-project or review

## Resources
- Python: *Automate the Boring Stuff* (free online), CS50P
- Data: *Python for Data Analysis* (Wes McKinney, free online)
- ML: Andrew Ng's Machine Learning Specialization, *Hands-On ML* (Géron), scikit-learn docs
- Practice: Kaggle Learn, Kaggle Titanic and House Prices competitions

## Tips
- Code along; don't just read.
- Finish a small project every 2-3 weeks.
- Always evaluate on held-out data.
