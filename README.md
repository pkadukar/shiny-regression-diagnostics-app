# 📊 Regression & Diagnostics Shiny App  
*Interactive Linear Regression Explorer using `mtcars`*

This Shiny application provides an interactive environment for performing **simple linear regression** using the built-in R dataset `mtcars`.  
Users can explore model behavior, visualize regression fits, and analyze diagnostic plots — all through a clean, themed UI built with **bslib**, **ggplot2**, and **plotly**.

---

## 🚀 Features

### 🔹 1. Interactive Regression Plot
- Choose predictor variables (`disp`, `hp`, `wt`, `qsec`)
- Adjust point size
- Toggle regression line and 95% confidence interval
- Explore dynamic, zoomable visualizations powered by **plotly**

### 🔹 2. Built-in Diagnostics
Assess model assumptions with:
- **Residuals vs Fitted** plot  
- **Normal Q–Q Plot** (with manually computed reference line for accuracy)

### 🔹 3. Data View
Display the first 12 rows of the dataset for quick inspection.

### 🔹 4. Clean Theming
Styled with:
- **Bootstrap “flatly” theme**
- Custom Google fonts (**Inter** and **Poppins**)
- Consistent color palette (`#7B1FA2` & `#26A69A`)

---

## 🧠 Concepts Demonstrated

This app reinforces key regression topics:

- Simple linear regression  
- Interpreting model coefficients  
- Understanding fitted values  
- Residual analysis  
- Checking normality assumptions  
- Detecting nonlinearity or heteroscedasticity  
- Basic UI/UX design in Shiny  

---

## 🛠️ Technologies Used

- **R**
- **Shiny**
- **ggplot2**
- **plotly**
- **bslib**
- **rlang**

---

## 📦 Required Packages

```r
library(shiny)
library(ggplot2)
library(plotly)
library(bslib)
library(rlang)

You can install any missing packages with:
install.packages(c("shiny", "ggplot2", "plotly", "bslib", "rlang"))
