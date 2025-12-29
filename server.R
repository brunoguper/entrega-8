library(shiny)

shinyServer(function(input, output, session) {
  
  datos <- mtcars
  
  # UI reactivo para rango de X según variable elegida
  output$xrange_ui <- renderUI({
    req(input$xvar)
    x <- datos[[input$xvar]]
    rng <- range(x, na.rm = TRUE)
    sliderInput("xrange", "Rango de X (filtro)",
                min = floor(rng[1]), max = ceiling(rng[2]),
                value = c(rng[1], rng[2]),
                step = (rng[2] - rng[1]) / 100)
  })
  
  # Datos filtrados
  datos_filtrados <- reactive({
    req(input$xvar, input$yvar, input$xrange)
    d <- datos
    x <- d[[input$xvar]]
    d[x >= input$xrange[1] & x <= input$xrange[2], , drop = FALSE]
  })
  
  # Gráfico
  output$scatter <- renderPlot({
    d <- datos_filtrados()
    req(nrow(d) >= 2)
    
    x <- d[[input$xvar]]
    y <- d[[input$yvar]]
    
    if (is.null(input$colorvar) || input$colorvar == "") {
      plot(x, y,
           xlab = input$xvar, ylab = input$yvar,
           pch = 19)
    } else {
      colvar <- as.factor(d[[input$colorvar]])
      plot(x, y,
           xlab = input$xvar, ylab = input$yvar,
           pch = 19,
           col = as.integer(colvar))
      legend("topright", legend = levels(colvar),
             col = seq_along(levels(colvar)), pch = 19, bty = "n",
             title = input$colorvar)
    }
    
    if (isTRUE(input$show_lm)) {
      fit <- lm(y ~ x)
      abline(fit, lwd = 2)
    }
  })
  
  # Resumen (correlación + lm)
  output$resumen <- renderPrint({
    d <- datos_filtrados()
    req(nrow(d) >= 2)
    
    x <- d[[input$xvar]]
    y <- d[[input$yvar]]
    
    cat("Filas (autos) en el filtro:", nrow(d), "\n")
    cat("Correlación (Pearson):", round(cor(x, y), 4), "\n\n")
    
    if (isTRUE(input$show_lm)) {
      fit <- lm(y ~ x)
      cat("Regresión (Y ~ X):\n")
      print(summary(fit)$coefficients)
    } else {
      cat("Regresión desactivada.\n")
    }
  })
  
  # Tabla
  output$tabla <- renderTable({
    head(datos_filtrados(), 15)
  }, rownames = TRUE)
  
})
