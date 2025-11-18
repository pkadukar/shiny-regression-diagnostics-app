# ---- Packages ----
library(rlang)      # for .data pronoun in ggplot
library(shiny)
library(ggplot2)
library(plotly)
library(bslib)      # theming + nice components

# ---- Theme (colors & fonts) ----
app_theme <- bs_theme(
  version = 5, bootswatch = "flatly",
  primary     = "#7B1FA2",          # purple accent
  secondary   = "#26A69A",          # teal accent
  base_font   = font_google("Inter"),
  heading_font= font_google("Poppins")
)

# Reusable colors for plots
col_points <- "#7B1FA2"
col_smooth <- "#26A69A"

# ---- UI ----
ui <- fluidPage(
  theme = app_theme,
  titlePanel(
    tagList(
      h2("DAT 301 · Regression & Diagnostics Explorer"),
      tags$div(
        tags$strong("Topic:"), " Simple Linear Regression with Residual Diagnostics (mtcars)",
        class = "text-muted"
      )
    )
  ),
  sidebarLayout(
    sidebarPanel(
      helpText("Choose a predictor and point size; optionally show the regression fit and confidence band."),
      selectInput(
        inputId = "xvar",
        label   = "Predictor (x-axis):",
        choices = c("Displacement (disp)" = "disp",
                    "Horsepower (hp)"     = "hp",
                    "Weight (wt)"         = "wt",
                    "1/4 mile time (qsec)"= "qsec"),
        selected = "wt"
      ),
      sliderInput("ptsize", "Point size", min = 1, max = 8, value = 4, step = 1),
      checkboxInput("show_line", "Show regression line", TRUE),
      checkboxInput("show_ci",   "Show 95% CI band",   TRUE),
      hr(),
      tags$small(
        "Dataset: ", tags$code("mtcars"), " (R built-in). ",
        "Response variable: ", tags$code("mpg")
      )
    ),
    mainPanel(
      # Overview card
      bslib::card(
        bslib::card_header("Overview"),
        bslib::card_body(
          p("This app demonstrates simple linear regression of ", code("mpg"),
            " against a user-chosen predictor from ", code("mtcars"), "."),
          p("Use the controls to change the predictor, point size, and whether to display the fitted line",
            " and its 95% confidence interval."),
          p("The ", strong("Diagnostics"), " tab shows Residuals vs Fitted and a Normal Q–Q plot",
            " to assess linearity, homoscedasticity, and normality assumptions.")
        )
      ),
      br(),
      tabsetPanel(
        tabPanel(
          "Interactive Plot",
          plotlyOutput("scatterPlot"),
          br(),
          verbatimTextOutput("lmSummary")
        ),
        tabPanel("Data", tableOutput("dataTable")),
        tabPanel(
          "Diagnostics",
          plotlyOutput("residPlot"),
          br(),
          plotlyOutput("qqPlot")
        )
      )
    )
  )
)

# ---- Server ----
server <- function(input, output, session) {
  
  data <- reactive(mtcars)
  
  # One reactive model reused across outputs
  model <- reactive({
    req(input$xvar)
    lm(reformulate(input$xvar, response = "mpg"), data = data())
  })
  
  diag_df <- reactive({
    m <- model()
    d <- data.frame(
      fitted = unname(fitted(m)),
      resid  = unname(residuals(m))
    )
    d
  })
  
  output$scatterPlot <- renderPlotly({
    req(input$xvar)
    df <- data()
    p <- ggplot(df, aes(x = .data[[input$xvar]], y = mpg)) +
      geom_point(alpha = 0.9, size = input$ptsize, color = col_points)
    
    if (isTRUE(input$show_line)) {
      p <- p + geom_smooth(
        method = "lm",
        se = isTRUE(input$show_ci),
        linewidth = 1,
        color = col_smooth,
        fill = col_smooth,
        alpha = 0.15
      )
    }
    
    p <- p +
      labs(
        x = input$xvar, y = "mpg",
        title = paste("mpg vs", input$xvar,
                      if (isTRUE(input$show_line)) "(with linear fit)" else "")
      ) +
      theme_minimal(base_size = 13) +
      theme(plot.title = element_text(face = "bold"))
    
    ggplotly(p)
  })
  
  output$lmSummary <- renderPrint({
    summary(model())
  })
  
  output$dataTable <- renderTable({
    head(data(), 12)
  })
  
  output$residPlot <- renderPlotly({
    d <- diag_df()
    p <- ggplot(d, aes(x = fitted, y = resid)) +
      geom_hline(yintercept = 0, linetype = "dashed", linewidth = 0.4) +
      geom_point(alpha = 0.9, color = col_points) +
      labs(title = "Residuals vs Fitted", x = "Fitted values", y = "Residuals") +
      theme_minimal(base_size = 13) +
      theme(plot.title = element_text(face = "bold"))
    ggplotly(p)
  })
  
  # ---- FIXED Q–Q PLOT (manual qq line for plotly) ----
  output$qqPlot <- renderPlotly({
    d <- diag_df()
    
    # Compute reference line (through Q1/Q3 of residuals)
    q <- quantile(d$resid, probs = c(0.25, 0.75), na.rm = TRUE)
    z <- qnorm(c(0.25, 0.75))
    slope     <- (q[2] - q[1]) / (z[2] - z[1])
    intercept <- q[1] - slope * z[1]
    
    p <- ggplot(d, aes(sample = resid)) +
      stat_qq(size = 1.7, color = col_points) +
      geom_abline(slope = slope, intercept = intercept, color = col_smooth) +
      labs(title = "Normal Q–Q Plot of Residuals",
           x = "Theoretical Quantiles", y = "Sample Quantiles") +
      theme_minimal(base_size = 13) +
      theme(plot.title = element_text(face = "bold"))
    
    ggplotly(p)
  })
}

shinyApp(ui, server)
