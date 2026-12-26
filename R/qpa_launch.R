#' Launch a QPATutorialsCourse Tutorial in the Browser
#'
#' Opens a tutorial in your default web browser. This is the recommended
#' way to run tutorials if you are using assistive technology or prefer working
#' in a browser rather than RStudio's internal viewer.
#'
#' In RStudio the tutorial runs as a background job in its own R session, so
#' the Console stays free for your own work while the tutorial is open, and
#' it opens in your browser as soon as it is ready. Stop the tutorial with the
#' red stop sign in the Background Jobs tab. Outside RStudio the tutorial runs
#' in the current R session.
#'
#' Called with no argument, prints the list of all tutorials grouped by topic,
#' with the title and description of each taken from the tutorial itself.
#'
#' @param tutorial A number (1-20) or a name matching part of the tutorial
#'   folder name (e.g., "bivariateCat", "regression", "logit"). Omit it to
#'   print the list of tutorials.
#'
#' @examples
#' \dontrun{
#' qpa_launch()                # list all tutorials
#' qpa_launch(1)               # R Basics Part 1
#' qpa_launch(7)               # Bivariate Description: Categorical
#' qpa_launch("bivariateCat")  # same as above, by name
#' }
#'
#' @export
qpa_launch <- function(tutorial = NULL) {
  tutorials <- qpa_tutorial_dirs()

  if (is.null(tutorial)) {
    return(qpa_tutorial_list())
  }

  if (is.numeric(tutorial)) {
    if (tutorial < 1 || tutorial > length(tutorials)) {
      stop("Tutorial number must be between 1 and ", length(tutorials), ".")
    }
    dir_name <- tutorials[tutorial]
  } else if (is.character(tutorial)) {
    matches <- tutorials[grepl(tutorial, tutorials, ignore.case = TRUE)]
    if (length(matches) == 0) {
      stop(
        "No tutorial found matching '", tutorial, "'.\n",
        "Run qpa_launch() with no argument to see the full list."
      )
    }
    if (length(matches) > 1) {
      stop(
        "Multiple tutorials match '", tutorial, "':\n",
        paste0("  ", matches, collapse = "\n"),
        "\nPlease be more specific or use the tutorial number."
      )
    }
    dir_name <- matches[1]
  } else {
    stop("'tutorial' must be a number or a character string.")
  }

  can_run_job <- rstudioapi::isAvailable() &&
    rstudioapi::hasFun("runScriptJob")

  if (!can_run_job) {
    options(shiny.launch.browser = TRUE)
    return(learnr::run_tutorial(
      name = dir_name,
      package = "QPATutorialsCourse",
      as_rstudio_job = FALSE,
      shiny_args = list(launch.browser = TRUE)
    ))
  }

  qpa_launch_job(dir_name)
}


# ---------------------------------------------------------------------------
# Run a tutorial as an RStudio background job and open it in the browser.
# learnr's own job mode asks RStudio to open the browser from inside the
# job, which fails on some machines and leaves only a printed address. Here
# the job serves the tutorial on a known port with no browser, and the
# student's own session waits for that port to answer, without holding the
# Console, then opens the default browser itself.
# ---------------------------------------------------------------------------
qpa_launch_job <- function(dir_name) {
  port <- httpuv::randomPort()
  url <- sprintf("http://127.0.0.1:%d", port)

  script <- sprintf(
    paste(
      "learnr::run_tutorial(",
      "  name = %s,",
      "  package = \"QPATutorialsCourse\",",
      "  as_rstudio_job = FALSE,",
      "  shiny_args = list(host = \"127.0.0.1\", port = %dL,",
      "                    launch.browser = FALSE)",
      ")",
      sep = "\n"
    ),
    deparse(dir_name), port
  )
  script_file <- tempfile("qpa_tutorial_", fileext = ".R")
  writeLines(script, script_file)

  rstudioapi::jobRunScript(
    path = script_file,
    name = paste("Tutorial:", dir_name),
    workingDir = getwd()
  )

  message(
    "Tutorial ", dir_name, " is starting in the background. It opens in ",
    "your web browser when it is ready, which can take up to a minute the ",
    "first time.\nThe Console stays free for your own work. To stop the ",
    "tutorial, click the red stop sign in the Background Jobs tab."
  )

  qpa_open_when_ready(url, port, started = Sys.time())
  invisible(url)
}


# Check every half second whether the tutorial is answering on its port,
# using later so that the Console is not held while waiting. Open the
# browser once it answers; give up after five minutes with the address.
qpa_open_when_ready <- function(url, port, started) {
  ready <- suppressWarnings(tryCatch(
    {
      con <- socketConnection("127.0.0.1", port, open = "r+", timeout = 1)
      close(con)
      TRUE
    },
    error = function(e) FALSE
  ))

  if (ready) {
    utils::browseURL(url)
  } else if (difftime(Sys.time(), started, units = "secs") > 300) {
    message(
      "The tutorial did not start within five minutes. Check the ",
      "Background Jobs tab for an error message."
    )
  } else {
    later::later(function() qpa_open_when_ready(url, port, started), 0.5)
  }
}


# ---------------------------------------------------------------------------
# The number -> folder map. Unchanged from before; pulled out so that
# qpa_launch() and qpa_tutorial_list() cannot drift apart.
# ---------------------------------------------------------------------------
qpa_tutorial_dirs <- function() {
  c(
    "01-rBasics1",
    "02-rBasics2",
    "03-levels",
    "04-univariateNom",
    "05-univariateOrd",
    "06-univariateInt",
    "07-bivariateCat",
    "08-bivariateCatInt",
    "09-bivariateInt",
    "10-inferencelogic",
    "11-hypothesisConfidence",
    "12-HypTestTwoCat",
    "13-HypTestOneCatOneInt",
    "14-regressionSimple",
    "15-regressionMultiple",
    "16-regressionPredictions",
    "17-regressionInteractions",
    "18-regressionPredictionsInteractions",
    "19-logit",
    "20-logitPredictions"
  )
}


# ---------------------------------------------------------------------------
# The only editorial content in this file: which tutorials form a block, and
# what a reader needs before starting the block. Update this when tutorials
# are renumbered.
# ---------------------------------------------------------------------------
qpa_tutorial_blocks <- function() {
  list(
    list(name = "Working in R",              first =  1, last =  2, needs = NULL),
    list(name = "Describing one variable",   first =  3, last =  6, needs = "1-2"),
    list(name = "Describing a relationship", first =  7, last =  9, needs = "3-6"),
    list(name = "Statistical inference",     first = 10, last = 13, needs = "3-9"),
    list(name = "Regression",                first = 14, last = 18, needs = "6, 9, 10-11"),
    list(name = "Logistic regression",       first = 19, last = 20, needs = "14-15")
  )
}


# Internal. Reached through qpa_launch() with no argument, which is the only
# name students need to know. Titles and descriptions are read from each
# tutorial's own YAML header, so they cannot fall out of step with the
# tutorials themselves. Returns the table invisibly, so x <- qpa_launch()
# still gives you a data frame.
qpa_tutorial_list <- function() {
  dirs <- qpa_tutorial_dirs()

  info <- tryCatch(
    as.data.frame(learnr::available_tutorials("QPATutorialsCourse")),
    error = function(e) NULL
  )

  title <- rep(NA_character_, length(dirs))
  desc  <- rep(NA_character_, length(dirs))
  if (!is.null(info) && all(c("name", "title", "description") %in% names(info))) {
    idx <- match(dirs, info$name)
    title <- info$title[idx]
    desc  <- info$description[idx]
  }
  title[is.na(title)] <- dirs[is.na(title)]
  desc[is.na(desc)]   <- ""
  desc <- gsub("\\s+", " ", trimws(desc))

  cat("\nQuantitative Political Analysis: ", length(dirs), " tutorials\n", sep = "")
  for (b in qpa_tutorial_blocks()) {
    header <- paste0("\n  ", b$name)
    if (!is.null(b$needs)) {
      header <- paste0(header, strrep(" ", max(2, 44 - nchar(b$name))),
                       "builds on ", b$needs)
    }
    cat(header, "\n", sep = "")
    for (i in b$first:b$last) {
      cat(sprintf("   %2d  %s\n", i, title[i]))
      if (nzchar(desc[i])) cat("       ", desc[i], "\n", sep = "")
    }
  }
  cat("\nOpen one with qpa_launch(4), or by name with qpa_launch(\"univariateNom\").\n")
  cat("Four tutorials have a reading behind them. List them with open_reading().\n\n")

  invisible(data.frame(
    number = seq_along(dirs), folder = dirs,
    title = title, description = desc,
    stringsAsFactors = FALSE
  ))
}
