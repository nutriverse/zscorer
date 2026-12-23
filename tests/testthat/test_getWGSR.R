library(zscorer)
context("Tests for getWGSR and addWGSR")

whz <- getWGSR(sex = 1,
               firstPart = 5.7,
               secondPart = 64.2,
               index = "wfh",
               standing = 3)

waz <- getWGSR(sex = 1,
               firstPart = 5.7,
               secondPart = 10 * 365.25 / 12,
               index = "wfa",
               standing = 3)

haz <- getWGSR(sex = 1,
               firstPart = 64.2,
               secondPart = 10 * 365.25 / 12,
               index = "hfa",
               standing = 3)

laz <- getWGSR(sex = 1,
               firstPart = 64.2,
               secondPart = 10 * 365.25 / 12,
               index = "lfa",
               standing = 3)

test_that("z-score is numeric", {
  expect_is(waz, "numeric")
  expect_is(haz, "numeric")
  expect_is(whz, "numeric")
  expect_is(laz, "numeric")
})

test_that("getWGSR same as getWGS", {
  expect_equal(round(waz, digits = 1), round(getWGS(sexObserved = 1,
                                                    firstPart = 5.7,
                                                    secondPart = 10,
                                                    index = "wfa"), digits = 1))
  expect_equal(round(haz, digits = 1), round(getWGS(sexObserved = 1,
                                                    firstPart = 64.2,
                                                    secondPart = 10,
                                                    index = "hfa"), digits = 1))
  expect_equal(round(whz, digits = 1), round(getWGS(sexObserved = 1,
                                                    firstPart = 5.7,
                                                    secondPart = 64.2,
                                                    index = "wfh"), digits = 1))
})


whz <- getWGSR(sex = 1,
               firstPart = 5.7,
               secondPart = 64.2,
               index = "wfb",
               standing = 3)

test_that("Result is NA when index is wrongly specified", {
  expect_true(is.na(whz))
})




testdata <- anthro3
testdata$age <- testdata$age * 365.25 / 12

addRow <- testdata[1, ]
addRow$height <- 0
testdata <- data.frame(rbind(testdata, addRow))

whz <- addWGSR(data = testdata,
               sex = "sex",
               firstPart = "weight",
               secondPart = "height",
               index = "wfh",
               standing = 3)

waz <- addWGSR(data = testdata,
               sex = "sex",
               firstPart = "weight",
               secondPart = "age",
               index = "wfa")

haz <- addWGSR(data = testdata,
               sex = "sex",
               firstPart = "height",
               secondPart = "age",
               index = "hfa",
               standing = 3)

laz <- addWGSR(data = testdata,
               sex = "sex",
               firstPart = "height",
               secondPart = "age",
               index = "lfa",
               standing = 3)

bfa <- addWGSR(data = testdata,
               sex = "sex",
               firstPart = "weight",
               secondPart = "height",
               thirdPart = "age",
               index = "bfa",
               standing = 3)

test_that("z-score is numeric", {
  expect_is(waz, "data.frame")
  expect_is(haz, "data.frame")
  expect_is(laz, "data.frame")
  expect_is(whz, "data.frame")
  expect_is(bfa, "data.frame")
})

whz <- addWGSR(data = testdata,
               sex = "age",
               firstPart = "weight",
               secondPart = "height",
               index = "wfb",
               standing = 3)

test_that("Result is NA when sex is wrongly specified", {
  expect_true(all(is.na(whz$wfbz)))
})

bfa <- addWGSR(data = testdata,
               sex = "sex",
               firstPart = "weight",
               secondPart = "height",
               index = "bfa",
               standing = 3)

test_that("Result is NA when thirdPart not specified when index is bfa", {
  expect_true(all(is.na(bfa$bfaz)))
})

test_that("Result for height == 0 is NA", {
  expect_true(is.na(bfa$bfaz[nrow(bfa)]))
})

test_that("Ages ending in .5 days round half up", {
  d_24m <- data.frame(sex = 1, age = 24 * (365.25 / 12),
                      weight = 13.9, height = 88.7)
  expect_equal(
    addWGSR(d_24m, "sex", "height", "age", index = "hfa")$hfaz,
    0.51
  )
  expect_equal(
    addWGSR(d_24m, "sex", "weight", "height", thirdPart = "age", index = "bfa")$bfaz,
    1.22
  )

  expect_equal(
    getWGSR(sex = 1, firstPart = 88.7, secondPart = 730.5, index = "hfa"),
    getWGSR(sex = 1, firstPart = 88.7, secondPart = 731, index = "hfa")
  )
  expect_equal(
    getWGSR(sex = 1, firstPart = 13.9, secondPart = 88.7,
            thirdPart = 730.5, index = "bfa"),
    getWGSR(sex = 1, firstPart = 13.9, secondPart = 88.7,
            thirdPart = 731, index = "bfa")
  )
  expect_equal(
    getWGSR(sex = 1, firstPart = 88.7, secondPart = 730.4, index = "hfa"),
    getWGSR(sex = 1, firstPart = 88.7, secondPart = 730, index = "hfa")
  )

  expect_equal(
    getWGSR(sex = 1, firstPart = 13.0, secondPart = 90.5, index = "mfa"),
    getWGSR(sex = 1, firstPart = 13.0, secondPart = 91, index = "mfa")
  )
  expect_equal(
    getWGSR(sex = 1, firstPart = 8.0, secondPart = 90.5, index = "ssa"),
    getWGSR(sex = 1, firstPart = 8.0, secondPart = 91, index = "ssa")
  )
  expect_equal(
    getWGSR(sex = 1, firstPart = 10.0, secondPart = 90.5, index = "tsa"),
    getWGSR(sex = 1, firstPart = 10.0, secondPart = 91, index = "tsa")
  )

  expect_equal(
    getWGSR(sex = 1, firstPart = 105.0, secondPart = 1704.5, index = "hfa"),
    getWGSR(sex = 1, firstPart = 105.0, secondPart = 1705, index = "hfa")
  )
  expect_equal(
    getWGSR(sex = 1, firstPart = 17.0, secondPart = 1704.5, index = "wfa"),
    getWGSR(sex = 1, firstPart = 17.0, secondPart = 1705, index = "wfa")
  )
})
