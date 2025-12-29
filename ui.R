library(shiny)

datos <- mtcars
vars_num <- names(datos)[sapply(datos, is.numeric)]

shinyUI(fluidPage(
  titlePanel("Explorador simple de mtcars (scatter + correlación)"),
  
  tags$div(
    tags$p(strong("Cómo usar:")),
    tags$ol(
      tags$li("Elegí variables X e Y (numéricas)."),
      tags$li("Ajustá el rango de X para filtrar autos."),
      tags$li("Opcional: coloreá por una variable (ej: cyl) y activá la regresión."),
      tags$li("Mirá el gráfico, el resumen y la tabla filtrada.")
    ),
    tags$hr()
  ),
  
  sidebarLayout(
    sidebarPanel(
      selectInput("xvar", "Variable X", choices = vars_num, selected = "wt"),
      selectInput("yvar", "Variable Y", choices = vars_num, selected = "mpg"),
      
      selectInput("colorvar", "Color por (opcional)",
                  choices = c("Ninguno" = "", vars_num),
                  selected = "cyl"),
      
      checkboxInput("show_lm", "Mostrar regresión lineal", value = TRUE),
      
      uiOutput("xrange_ui"),
      
      helpText("Tip: si elegís el mismo X e Y, la correlación será 1 y el gráfico es una diagonal.")
    ),
    
    mainPanel(
      plotOutput("scatter", height = "380px"),
      tags$hr(),
      verbatimTextOutput("resumen"),
      tags$hr(),
      tableOutput("tabla")
    )
  )
))
