---
sort: 1
---

# How to Sign Up 

## Overview 

The 2024 SI Data Fitting Challenge will test the ability of MRSI data processing and spectral analysis pipelines to create accurate metabolite maps from simulated MRSI data contaminated by noise, residual water signals, and unsuppressed lipid signals:
- The metabolite signals were created using spectral basis functions obtained by quantum mechanics simulation for an FID-MRSI acquisition at 3T. Macromolecular signals generated from in vivo measurement were also included.
- The water signals were created using Bloch equation simulation to simulate residual water signals after WET water suppression with one frequency-selective saturation pulse (50 Hz bandwidth).
- The lipid signals were created using high-resolution lipid signals acquired from in vivo experiments without any suppression pulses.
- The spatial distribution of metabolite, water, and lipid signals was simulated based on anatomical structural images and B0 inhomogeneity maps from in vivo experiments at 3T as well as literature values.

The Challenge includes 24 training data sets, each consisting of noise and nuisance signal contaminated FID-MRSI data, anatomical structural image, and B0 inhomogeneity map along with the ground truth of the metabolite concentration maps, metabolite signals (after removal of macromolecular signals) and nuisance signals (residual water and unsuppressed lipid signals). Separate testing data that have slightly different spectral artifacts will be released in July for evaluation and comparison.

### Step 0 - Feel Free to Browse the Data

You know, "Try before you buy!". Here's a link to a page describing the Data formats and contents of a single Challenge data set. We have also provided example code for reading this data set in both Python and Matlab. 

[The Data Format and Example Data Page](data_format_and_description.md)

### Step 1 - Email Us

To allow us to register your (and/or your team) in the competition, send us email an email at **fittingchallenge2024@gmail.com** that includes: 
- Give us your **'Team Name'** for describing you in the rankings.
- Provide an **Institution or Affiliation** to which you belong.
- A **valid email** by which we can contact you.

### Step 2 - What you get next ... 

- We will give you access to a Box Folder (hosted by Duke University) that you can use for uploading results. Only you/your team will have access to that folder.
- We will send you a link to download the training data and another one for the testing data.
- We will also send you a 'Unique ID' that you should use to identify yourself if you email questions and your submitted results when you upload them.

### Step 3 - Ongoing Reminders, Questions and Hysterical Rejoinder

We may occasionally email participants with any ongoing updates to the data or rules.

We will also update the [FAQ Page](faq_page.md) with any relevant info/questions.

## Questions?

If you have questions, comments or some other issue, please email to **fittingchallenge2024@gmail.com** 
