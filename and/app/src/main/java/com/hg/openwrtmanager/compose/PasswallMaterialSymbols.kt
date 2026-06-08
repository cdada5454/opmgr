package com.hg.openwrtmanager.compose

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathFillType
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.graphics.vector.path
import androidx.compose.ui.unit.dp

object PasswallMaterialSymbols {
    val SwapDrivingAppsWheel: ImageVector
        get() {
            if (_swapDrivingAppsWheel != null) return _swapDrivingAppsWheel!!
            _swapDrivingAppsWheel = ImageVector.Builder(
                name = "swap_driving_apps_wheel",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(8.04f, 21.4f)
                    quadTo(6.18f, 20.6f, 4.79f, 19.21f)
                    reflectiveQuadTo(2.6f, 15.96f)
                    reflectiveQuadTo(1.8f, 11.99f)
                    reflectiveQuadTo(2.6f, 8.03f)
                    reflectiveQuadTo(4.79f, 4.79f)
                    reflectiveQuadTo(8.04f, 2.6f)
                    reflectiveQuadTo(12.01f, 1.8f)
                    reflectiveQuadToRelative(3.96f, 0.8f)
                    reflectiveQuadToRelative(3.24f, 2.19f)
                    reflectiveQuadTo(21.4f, 8.03f)
                    reflectiveQuadToRelative(0.8f, 3.96f)
                    reflectiveQuadToRelative(-0.8f, 3.97f)
                    reflectiveQuadToRelative(-2.19f, 3.25f)
                    reflectiveQuadTo(15.97f, 21.4f)
                    reflectiveQuadToRelative(-3.96f, 0.8f)
                    reflectiveQuadTo(8.04f, 21.4f)
                    close()
                    moveToRelative(6.87f, -5.03f)
                    quadToRelative(1.42f, 0.43f, 2.67f, 1.25f)
                    quadToRelative(1.12f, -1.14f, 1.73f, -2.58f)
                    reflectiveQuadTo(19.93f, 12f)
                    quadToRelative(0f, -3.31f, -2.31f, -5.62f)
                    reflectiveQuadTo(12f, 4.07f)
                    reflectiveQuadTo(6.38f, 6.38f)
                    reflectiveQuadTo(4.07f, 12f)
                    quadToRelative(0f, 1.6f, 0.6f, 3.05f)
                    reflectiveQuadToRelative(1.74f, 2.57f)
                    quadTo(7.67f, 16.8f, 9.09f, 16.37f)
                    reflectiveQuadTo(12f, 15.93f)
                    reflectiveQuadToRelative(2.91f, 0.43f)
                    close()
                    moveToRelative(-4.91f, 1.82f)
                    quadTo(9.04f, 18.43f, 8.16f, 18.93f)
                    quadToRelative(0.88f, 0.5f, 1.84f, 0.75f)
                    reflectiveQuadTo(12f, 19.93f)
                    quadToRelative(1.03f, 0f, 1.99f, -0.25f)
                    reflectiveQuadToRelative(1.84f, -0.75f)
                    quadToRelative(-0.88f, -0.5f, -1.84f, -0.75f)
                    reflectiveQuadTo(12f, 17.93f)
                    reflectiveQuadToRelative(-1.99f, 0.25f)
                    close()
                    moveTo(7.03f, 11.01f)
                    quadToRelative(0.43f, 0f, 0.71f, -0.29f)
                    reflectiveQuadTo(8.03f, 10.01f)
                    reflectiveQuadTo(7.74f, 9.3f)
                    reflectiveQuadTo(7.03f, 9.01f)
                    reflectiveQuadTo(6.32f, 9.3f)
                    reflectiveQuadTo(6.03f, 10.01f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    close()
                    moveTo(10.74f, 7.74f)
                    quadTo(11.03f, 7.45f, 11.03f, 7.03f)
                    reflectiveQuadTo(10.74f, 6.32f)
                    reflectiveQuadTo(10.03f, 6.03f)
                    reflectiveQuadTo(9.32f, 6.32f)
                    reflectiveQuadTo(9.03f, 7.03f)
                    reflectiveQuadTo(9.32f, 7.74f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    reflectiveQuadTo(10.74f, 7.74f)
                    close()
                    moveToRelative(6.22f, 3.28f)
                    quadToRelative(0.43f, 0f, 0.71f, -0.29f)
                    reflectiveQuadToRelative(0.29f, -0.71f)
                    reflectiveQuadTo(17.68f, 9.31f)
                    reflectiveQuadTo(16.96f, 9.02f)
                    reflectiveQuadTo(16.25f, 9.31f)
                    reflectiveQuadToRelative(-0.29f, 0.71f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    close()
                    moveToRelative(-3.55f, 2.39f)
                    quadTo(14f, 12.83f, 14f, 12f)
                    quadToRelative(0f, -0.33f, -0.1f, -0.64f)
                    reflectiveQuadTo(13.6f, 10.8f)
                    lineTo(14.95f, 7.4f)
                    quadTo(15.13f, 7f, 14.96f, 6.61f)
                    quadTo(14.8f, 6.22f, 14.4f, 6.05f)
                    quadTo(14.03f, 5.88f, 13.64f, 6.04f)
                    reflectiveQuadTo(13.1f, 6.6f)
                    lineTo(11.75f, 10f)
                    quadTo(11f, 10.13f, 10.5f, 10.69f)
                    reflectiveQuadTo(10f, 12f)
                    quadToRelative(0f, 0.82f, 0.59f, 1.41f)
                    reflectiveQuadTo(12f, 14f)
                    reflectiveQuadToRelative(1.41f, -0.59f)
                    close()
                    moveTo(12f, 15.93f)
                    close()
                    moveToRelative(0f, -5.09f)
                    close()
                    moveToRelative(0f, 7.09f)
                    close()
                }
            }.build()
            return _swapDrivingAppsWheel!!
        }

    val Subscriptions: ImageVector
        get() {
            if (_subscriptions != null) return _subscriptions!!
            _subscriptions = ImageVector.Builder(
                name = "subscriptions",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(4.07f, 22.2f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(1.8f, 19.93f)
                    verticalLineTo(10.07f)
                    quadTo(1.8f, 9.13f, 2.46f, 8.46f)
                    reflectiveQuadTo(4.07f, 7.8f)
                    horizontalLineTo(19.93f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadToRelative(0.67f, 1.61f)
                    verticalLineToRelative(9.86f)
                    quadToRelative(0f, 0.94f, -0.67f, 1.61f)
                    reflectiveQuadTo(19.93f, 22.2f)
                    horizontalLineTo(4.07f)
                    close()
                    moveToRelative(0f, -2.28f)
                    horizontalLineTo(19.93f)
                    verticalLineTo(10.07f)
                    horizontalLineTo(4.07f)
                    verticalLineToRelative(9.86f)
                    close()
                    moveTo(10f, 19f)
                    lineToRelative(6f, -4f)
                    lineTo(10f, 11f)
                    verticalLineToRelative(8f)
                    close()
                    moveTo(4f, 6.8f)
                    verticalLineToRelative(-2f)
                    horizontalLineTo(20f)
                    verticalLineToRelative(2f)
                    horizontalLineTo(4f)
                    close()
                    moveToRelative(3f, -3f)
                    verticalLineToRelative(-2f)
                    horizontalLineTo(17f)
                    verticalLineToRelative(2f)
                    horizontalLineTo(7f)
                    close()
                    moveTo(4.07f, 19.93f)
                    verticalLineTo(10.07f)
                    verticalLineToRelative(9.86f)
                    close()
                }
            }.build()
            return _subscriptions!!
        }

    val PrecisionManufacturing: ImageVector
        get() {
            if (_precisionManufacturing != null) return _precisionManufacturing!!
            _precisionManufacturing = ImageVector.Builder(
                name = "precision_manufacturing",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(3.84f, 21.14f)
                    verticalLineTo(17.86f)
                    horizontalLineTo(7.08f)
                    lineTo(4.64f, 9.87f)
                    quadTo(3.86f, 9.5f, 3.35f, 8.72f)
                    reflectiveQuadTo(2.84f, 7f)
                    quadToRelative(0f, -1.33f, 0.93f, -2.26f)
                    reflectiveQuadTo(6.02f, 3.81f)
                    quadToRelative(1.05f, 0f, 1.87f, 0.61f)
                    reflectiveQuadTo(9.03f, 6f)
                    horizontalLineToRelative(2.91f)
                    verticalLineTo(5f)
                    quadToRelative(0f, -0.46f, 0.31f, -0.78f)
                    reflectiveQuadTo(13.02f, 3.91f)
                    quadToRelative(0.22f, 0f, 0.43f, 0.09f)
                    reflectiveQuadToRelative(0.37f, 0.28f)
                    lineTo(15.46f, 2.73f)
                    quadTo(15.71f, 2.5f, 16.05f, 2.43f)
                    reflectiveQuadToRelative(0.67f, 0.09f)
                    lineToRelative(3.9f, 1.8f)
                    quadToRelative(0.34f, 0.16f, 0.46f, 0.49f)
                    reflectiveQuadTo(21.05f, 5.45f)
                    quadTo(20.89f, 5.78f, 20.57f, 5.88f)
                    reflectiveQuadTo(19.93f, 5.83f)
                    lineTo(16.4f, 4.21f)
                    lineTo(14.12f, 6.34f)
                    verticalLineTo(7.65f)
                    lineTo(16.4f, 9.74f)
                    lineTo(19.93f, 8.13f)
                    quadTo(20.24f, 7.99f, 20.57f, 8.09f)
                    reflectiveQuadToRelative(0.48f, 0.4f)
                    quadToRelative(0.17f, 0.34f, 0.04f, 0.65f)
                    reflectiveQuadTo(20.61f, 9.63f)
                    lineToRelative(-3.88f, 1.84f)
                    quadToRelative(-0.34f, 0.17f, -0.68f, 0.11f)
                    reflectiveQuadTo(15.46f, 11.27f)
                    lineTo(13.82f, 9.72f)
                    quadTo(13.66f, 9.87f, 13.45f, 9.98f)
                    reflectiveQuadToRelative(-0.43f, 0.11f)
                    quadToRelative(-0.46f, 0f, -0.78f, -0.31f)
                    reflectiveQuadTo(11.93f, 9f)
                    verticalLineTo(8f)
                    horizontalLineTo(9.03f)
                    quadTo(8.94f, 8.24f, 8.82f, 8.48f)
                    reflectiveQuadTo(8.52f, 8.94f)
                    lineToRelative(4.83f, 8.93f)
                    horizontalLineToRelative(3.81f)
                    verticalLineToRelative(3.28f)
                    horizontalLineTo(3.84f)
                    close()
                    moveTo(6.74f, 7.71f)
                    quadTo(7.02f, 7.43f, 7.02f, 7f)
                    reflectiveQuadTo(6.74f, 6.29f)
                    reflectiveQuadTo(6.02f, 6f)
                    reflectiveQuadTo(5.31f, 6.29f)
                    reflectiveQuadTo(5.02f, 7f)
                    reflectiveQuadTo(5.31f, 7.71f)
                    reflectiveQuadTo(6.02f, 8f)
                    reflectiveQuadTo(6.74f, 7.71f)
                    close()
                    moveToRelative(2.4f, 10.15f)
                    horizontalLineToRelative(1.91f)
                    lineTo(6.91f, 10.15f)
                    quadTo(6.89f, 10.16f, 6.84f, 10.16f)
                    reflectiveQuadToRelative(-0.06f, 0f)
                    lineToRelative(2.35f, 7.7f)
                    close()
                    moveToRelative(1.91f, 0f)
                    close()
                }
            }.build()
            return _precisionManufacturing!!
        }

    val Box: ImageVector
        get() {
            if (_box != null) return _box!!
            _box = ImageVector.Builder(
                name = "box",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(5.07f, 8.28f)
                    verticalLineTo(18.93f)
                    horizontalLineTo(18.93f)
                    verticalLineTo(8.28f)
                    horizontalLineTo(16.11f)
                    verticalLineToRelative(8.01f)
                    lineTo(12f, 14.24f)
                    lineTo(7.89f, 16.29f)
                    verticalLineTo(8.28f)
                    horizontalLineTo(5.07f)
                    close()
                    moveToRelative(0f, 12.92f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(2.8f, 18.93f)
                    verticalLineTo(6.74f)
                    quadToRelative(0f, -0.4f, 0.13f, -0.77f)
                    reflectiveQuadTo(3.32f, 5.29f)
                    lineTo(4.74f, 3.56f)
                    quadTo(5.05f, 3.18f, 5.51f, 2.98f)
                    reflectiveQuadTo(6.45f, 2.79f)
                    horizontalLineTo(17.55f)
                    quadToRelative(0.49f, 0f, 0.95f, 0.19f)
                    reflectiveQuadToRelative(0.76f, 0.58f)
                    lineToRelative(1.42f, 1.72f)
                    quadToRelative(0.26f, 0.31f, 0.39f, 0.68f)
                    reflectiveQuadTo(21.2f, 6.74f)
                    verticalLineTo(18.93f)
                    quadToRelative(0f, 0.94f, -0.67f, 1.61f)
                    reflectiveQuadTo(18.93f, 21.2f)
                    horizontalLineTo(5.07f)
                    close()
                    moveTo(5.61f, 6.07f)
                    horizontalLineTo(18.39f)
                    lineToRelative(-0.85f, -1f)
                    horizontalLineTo(6.46f)
                    lineToRelative(-0.85f, 1f)
                    close()
                    moveToRelative(4.5f, 2.22f)
                    verticalLineTo(12.7f)
                    lineTo(12f, 11.75f)
                    lineToRelative(1.89f, 0.95f)
                    verticalLineTo(8.28f)
                    horizontalLineTo(10.11f)
                    close()
                    moveToRelative(-5.04f, 0f)
                    horizontalLineTo(7.89f)
                    horizontalLineTo(12f)
                    horizontalLineToRelative(4.11f)
                    horizontalLineToRelative(2.82f)
                    horizontalLineTo(5.07f)
                    close()
                }
            }.build()
            return _box!!
        }

    val HandMeal: ImageVector
        get() {
            if (_handMeal != null) return _handMeal!!
            _handMeal = ImageVector.Builder(
                name = "hand_meal",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(0.8f, 13.16f)
                    verticalLineTo(10.89f)
                    horizontalLineTo(2.86f)
                    quadTo(3.24f, 7.72f, 5.47f, 5.48f)
                    reflectiveQuadToRelative(5.4f, -2.62f)
                    verticalLineTo(1.8f)
                    horizontalLineToRelative(2.27f)
                    verticalLineTo(2.86f)
                    quadToRelative(3.17f, 0.39f, 5.4f, 2.62f)
                    reflectiveQuadToRelative(2.61f, 5.41f)
                    horizontalLineToRelative(2.06f)
                    verticalLineToRelative(2.27f)
                    horizontalLineTo(0.8f)
                    close()
                    moveTo(5.18f, 10.89f)
                    horizontalLineTo(18.83f)
                    quadTo(18.44f, 8.4f, 16.52f, 6.74f)
                    reflectiveQuadTo(12f, 5.08f)
                    quadToRelative(-2.59f, 0f, -4.51f, 1.66f)
                    reflectiveQuadTo(5.18f, 10.89f)
                    close()
                    moveToRelative(9.44f, 2.16f)
                    horizontalLineTo(8.11f)
                    verticalLineToRelative(6f)
                    horizontalLineToRelative(5.68f)
                    quadToRelative(0.52f, 0f, 1f, -0.17f)
                    reflectiveQuadToRelative(0.88f, -0.52f)
                    lineToRelative(4.12f, -3.4f)
                    quadTo(19.57f, 14.74f, 19.29f, 14.64f)
                    reflectiveQuadTo(18.72f, 14.51f)
                    quadToRelative(-0.41f, -0.05f, -0.8f, 0.07f)
                    reflectiveQuadToRelative(-0.74f, 0.39f)
                    lineTo(14.6f, 17.05f)
                    horizontalLineTo(10.11f)
                    verticalLineToRelative(-2f)
                    horizontalLineTo(13.9f)
                    lineTo(15f, 14.15f)
                    quadToRelative(0.14f, -0.09f, 0.19f, -0.23f)
                    reflectiveQuadToRelative(0.04f, -0.3f)
                    quadToRelative(-0.01f, -0.23f, -0.19f, -0.4f)
                    reflectiveQuadTo(14.62f, 13.05f)
                    close()
                    moveToRelative(-8.67f, 0f)
                    horizontalLineToRelative(-2f)
                    verticalLineToRelative(7f)
                    horizontalLineToRelative(2f)
                    verticalLineToRelative(-7f)
                    close()
                    moveTo(5.83f, 22.2f)
                    horizontalLineTo(4.07f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(1.8f, 19.93f)
                    verticalLineTo(13.17f)
                    quadToRelative(0f, -0.94f, 0.67f, -1.61f)
                    reflectiveQuadTo(4.07f, 10.89f)
                    horizontalLineTo(14.61f)
                    quadToRelative(2.11f, 0f, 4.07f, 0.72f)
                    reflectiveQuadToRelative(3.17f, 2.43f)
                    lineToRelative(0.88f, 1.27f)
                    lineToRelative(-5.66f, 4.7f)
                    quadTo(16.37f, 20.6f, 15.53f, 20.9f)
                    reflectiveQuadToRelative(-1.74f, 0.3f)
                    horizontalLineTo(7.7f)
                    quadTo(7.38f, 21.66f, 6.9f, 21.93f)
                    reflectiveQuadTo(5.83f, 22.2f)
                    close()
                    moveTo(12f, 10.89f)
                    close()
                }
            }.build()
            return _handMeal!!
        }

    val RuleFolder: ImageVector
        get() {
            if (_ruleFolder != null) return _ruleFolder!!
            _ruleFolder = ImageVector.Builder(
                name = "rule_folder",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(7.81f, 16.4f)
                    lineToRelative(4.87f, -4.87f)
                    lineToRelative(-1.49f, -1.5f)
                    lineTo(7.81f, 13.44f)
                    lineTo(6.45f, 12.07f)
                    lineToRelative(-1.47f, 1.5f)
                    lineTo(7.81f, 16.4f)
                    close()
                    moveToRelative(6.63f, -0.06f)
                    lineTo(15.98f, 14.8f)
                    lineToRelative(1.54f, 1.54f)
                    lineToRelative(1.47f, -1.47f)
                    lineTo(17.45f, 13.33f)
                    lineToRelative(1.54f, -1.54f)
                    lineTo(17.52f, 10.32f)
                    lineToRelative(-1.54f, 1.54f)
                    lineTo(14.44f, 10.32f)
                    lineToRelative(-1.47f, 1.47f)
                    lineToRelative(1.54f, 1.54f)
                    lineToRelative(-1.54f, 1.54f)
                    lineToRelative(1.47f, 1.47f)
                    close()
                    moveTo(4.07f, 20.2f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(1.8f, 17.93f)
                    verticalLineTo(6.07f)
                    quadTo(1.8f, 5.13f, 2.46f, 4.46f)
                    reflectiveQuadTo(4.07f, 3.8f)
                    horizontalLineTo(9.91f)
                    lineTo(12f, 5.89f)
                    horizontalLineToRelative(7.93f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadTo(22.2f, 8.16f)
                    verticalLineToRelative(9.77f)
                    quadToRelative(0f, 0.94f, -0.67f, 1.61f)
                    reflectiveQuadTo(19.93f, 20.2f)
                    horizontalLineTo(4.07f)
                    close()
                    moveToRelative(0f, -2.28f)
                    horizontalLineTo(19.93f)
                    verticalLineTo(8.16f)
                    horizontalLineTo(11.06f)
                    lineTo(8.97f, 6.07f)
                    horizontalLineTo(4.07f)
                    verticalLineTo(17.93f)
                    close()
                    moveToRelative(0f, 0f)
                    verticalLineTo(6.07f)
                    verticalLineTo(8.16f)
                    verticalLineToRelative(9.77f)
                    close()
                }
            }.build()
            return _ruleFolder!!
        }

    val LocalFireDepartment: ImageVector
        get() {
            if (_localFireDepartment != null) return _localFireDepartment!!
            _localFireDepartment = ImageVector.Builder(
                name = "local_fire_department",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(6.16f, 14f)
                    quadToRelative(0f, 1.17f, 0.45f, 2.23f)
                    reflectiveQuadToRelative(1.29f, 1.88f)
                    quadTo(7.87f, 18.01f, 7.87f, 17.93f)
                    reflectiveQuadToRelative(0f, -0.17f)
                    quadTo(7.91f, 17f, 8.21f, 16.34f)
                    reflectiveQuadTo(9.07f, 15.13f)
                    lineTo(12f, 12.24f)
                    lineToRelative(2.94f, 2.89f)
                    quadToRelative(0.55f, 0.55f, 0.85f, 1.21f)
                    reflectiveQuadToRelative(0.33f, 1.42f)
                    quadToRelative(0f, 0.1f, 0f, 0.17f)
                    reflectiveQuadToRelative(-0.02f, 0.17f)
                    quadToRelative(0.84f, -0.82f, 1.29f, -1.88f)
                    reflectiveQuadTo(17.84f, 14f)
                    quadToRelative(0f, -1.18f, -0.43f, -2.25f)
                    reflectiveQuadTo(16.17f, 9.85f)
                    quadToRelative(-0.5f, 0.3f, -1.04f, 0.45f)
                    reflectiveQuadToRelative(-1.1f, 0.15f)
                    quadToRelative(-1.53f, 0f, -2.68f, -0.98f)
                    reflectiveQuadTo(9.94f, 7.04f)
                    quadTo(9.02f, 7.83f, 8.31f, 8.69f)
                    reflectiveQuadTo(7.13f, 10.42f)
                    reflectiveQuadTo(6.4f, 12.2f)
                    reflectiveQuadTo(6.16f, 14f)
                    close()
                    moveTo(12f, 15.43f)
                    lineToRelative(-1.34f, 1.32f)
                    quadTo(10.4f, 17f, 10.26f, 17.33f)
                    reflectiveQuadToRelative(-0.14f, 0.68f)
                    quadToRelative(0f, 0.75f, 0.55f, 1.29f)
                    reflectiveQuadTo(12f, 19.84f)
                    reflectiveQuadToRelative(1.33f, -0.54f)
                    reflectiveQuadToRelative(0.55f, -1.29f)
                    quadToRelative(0f, -0.37f, -0.14f, -0.69f)
                    reflectiveQuadToRelative(-0.4f, -0.58f)
                    lineTo(12f, 15.43f)
                    close()
                    moveTo(12.12f, 2.81f)
                    verticalLineTo(6.3f)
                    quadToRelative(0f, 0.8f, 0.55f, 1.34f)
                    reflectiveQuadToRelative(1.35f, 0.54f)
                    quadToRelative(0.43f, 0f, 0.79f, -0.18f)
                    reflectiveQuadTo(15.46f, 7.47f)
                    lineTo(15.97f, 6.84f)
                    quadToRelative(1.92f, 1.09f, 3.04f, 3.01f)
                    reflectiveQuadTo(20.12f, 14f)
                    quadToRelative(0f, 3.4f, -2.36f, 5.76f)
                    reflectiveQuadTo(12f, 22.12f)
                    reflectiveQuadTo(6.24f, 19.76f)
                    reflectiveQuadTo(3.88f, 14f)
                    quadToRelative(0f, -3.27f, 2.22f, -6.23f)
                    reflectiveQuadTo(12.12f, 2.81f)
                    close()
                }
            }.build()
            return _localFireDepartment!!
        }

    val GlobeAsia: ImageVector
        get() {
            if (_globeAsia != null) return _globeAsia!!
            _globeAsia = ImageVector.Builder(
                name = "globe_asia",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(11.91f, 19.95f)
                    quadToRelative(-0.82f, 0f, -1.4f, -0.59f)
                    reflectiveQuadTo(9.93f, 17.95f)
                    reflectiveQuadToRelative(0.58f, -1.4f)
                    reflectiveQuadToRelative(1.4f, -0.58f)
                    lineTo(12.5f, 15.4f)
                    quadToRelative(0.2f, -0.19f, 0.46f, -0.31f)
                    reflectiveQuadTo(13.5f, 14.98f)
                    quadToRelative(0.57f, 0f, 0.98f, 0.42f)
                    reflectiveQuadToRelative(0.41f, 0.99f)
                    verticalLineToRelative(0.42f)
                    quadToRelative(0f, 0.49f, 0.32f, 0.82f)
                    reflectiveQuadToRelative(0.82f, 0.33f)
                    quadToRelative(0.37f, 0f, 0.67f, -0.22f)
                    reflectiveQuadToRelative(0.42f, -0.57f)
                    lineToRelative(0.3f, -0.82f)
                    quadToRelative(0.22f, -0.59f, 0.71f, -0.98f)
                    reflectiveQuadToRelative(1.14f, -0.38f)
                    quadToRelative(0.27f, -0.69f, 0.43f, -1.44f)
                    reflectiveQuadTo(19.85f, 12f)
                    quadToRelative(0f, -2.2f, -1.1f, -4.02f)
                    reflectiveQuadTo(15.87f, 5.12f)
                    verticalLineTo(6.06f)
                    quadToRelative(0f, 0.82f, -0.58f, 1.4f)
                    reflectiveQuadToRelative(-1.4f, 0.58f)
                    horizontalLineTo(12.9f)
                    verticalLineToRelative(1.98f)
                    quadToRelative(0f, 0.42f, -0.29f, 0.71f)
                    reflectiveQuadToRelative(-0.71f, 0.28f)
                    horizontalLineTo(10.92f)
                    verticalLineTo(12.7f)
                    quadToRelative(0f, 0.55f, -0.37f, 0.92f)
                    reflectiveQuadTo(9.63f, 13.99f)
                    quadTo(9.29f, 13.99f, 9f, 13.84f)
                    reflectiveQuadTo(8.54f, 13.42f)
                    lineTo(6.95f, 11.01f)
                    horizontalLineTo(5.96f)
                    verticalLineTo(12f)
                    quadToRelative(0f, 0.77f, -0.51f, 1.31f)
                    reflectiveQuadTo(4.21f, 13.96f)
                    quadTo(4.86f, 16.54f, 7f, 18.25f)
                    reflectiveQuadToRelative(4.91f, 1.71f)
                    close()
                    moveToRelative(1.98f, -5.97f)
                    quadToRelative(-0.42f, 0f, -0.71f, -0.29f)
                    reflectiveQuadTo(12.9f, 12.99f)
                    reflectiveQuadToRelative(0.28f, -0.7f)
                    reflectiveQuadToRelative(0.71f, -0.28f)
                    horizontalLineToRelative(0.99f)
                    quadToRelative(0.42f, 0f, 0.71f, 0.28f)
                    reflectiveQuadToRelative(0.28f, 0.7f)
                    reflectiveQuadTo(15.59f, 13.7f)
                    reflectiveQuadToRelative(-0.71f, 0.29f)
                    horizontalLineTo(13.89f)
                    close()
                    moveToRelative(2.3f, -2.98f)
                    quadToRelative(-0.49f, 0f, -0.78f, -0.38f)
                    reflectiveQuadTo(15.28f, 9.77f)
                    lineTo(15.65f, 8.69f)
                    quadTo(15.75f, 8.39f, 16f, 8.22f)
                    reflectiveQuadTo(16.54f, 8.04f)
                    quadToRelative(0.49f, 0f, 0.78f, 0.38f)
                    reflectiveQuadToRelative(0.14f, 0.85f)
                    lineToRelative(-0.38f, 1.09f)
                    quadToRelative(-0.1f, 0.3f, -0.35f, 0.47f)
                    reflectiveQuadTo(16.2f, 11.01f)
                    close()
                    moveTo(11.91f, 22.2f)
                    quadToRelative(-2.12f, 0f, -3.98f, -0.8f)
                    reflectiveQuadTo(4.69f, 19.22f)
                    reflectiveQuadTo(2.51f, 15.98f)
                    reflectiveQuadTo(1.7f, 12f)
                    reflectiveQuadTo(2.51f, 8.02f)
                    reflectiveQuadTo(4.69f, 4.78f)
                    reflectiveQuadTo(7.92f, 2.6f)
                    reflectiveQuadTo(11.91f, 1.8f)
                    reflectiveQuadToRelative(3.98f, 0.8f)
                    reflectiveQuadToRelative(3.24f, 2.18f)
                    reflectiveQuadToRelative(2.18f, 3.24f)
                    reflectiveQuadTo(22.11f, 12f)
                    reflectiveQuadToRelative(-0.8f, 3.98f)
                    reflectiveQuadToRelative(-2.18f, 3.24f)
                    reflectiveQuadTo(15.89f, 21.4f)
                    reflectiveQuadToRelative(-3.98f, 0.8f)
                    close()
                }
            }.build()
            return _globeAsia!!
        }

    val Graph2: ImageVector
        get() {
            if (_graph2 != null) return _graph2!!
            _graph2 = ImageVector.Builder(
                name = "graph_2",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(4.68f, 22.2f)
                    quadToRelative(-1.32f, 0f, -2.23f, -0.92f)
                    reflectiveQuadTo(1.52f, 19.05f)
                    quadToRelative(0f, -1.01f, 0.57f, -1.81f)
                    reflectiveQuadTo(3.56f, 16.1f)
                    verticalLineTo(14.02f)
                    quadToRelative(0f, -1.31f, 0.92f, -2.23f)
                    reflectiveQuadTo(6.71f, 10.87f)
                    horizontalLineToRelative(4.16f)
                    verticalLineTo(7.89f)
                    quadTo(9.98f, 7.55f, 9.41f, 6.76f)
                    reflectiveQuadTo(8.84f, 4.95f)
                    quadToRelative(0f, -1.31f, 0.92f, -2.24f)
                    reflectiveQuadTo(12f, 1.8f)
                    reflectiveQuadToRelative(2.23f, 0.92f)
                    reflectiveQuadToRelative(0.92f, 2.24f)
                    quadToRelative(0f, 1.01f, -0.57f, 1.81f)
                    reflectiveQuadTo(13.13f, 7.89f)
                    verticalLineToRelative(2.98f)
                    horizontalLineToRelative(4.16f)
                    quadToRelative(1.31f, 0f, 2.23f, 0.92f)
                    reflectiveQuadToRelative(0.92f, 2.23f)
                    verticalLineTo(16.1f)
                    quadToRelative(0.89f, 0.33f, 1.46f, 1.13f)
                    reflectiveQuadToRelative(0.57f, 1.81f)
                    quadToRelative(0f, 1.31f, -0.92f, 2.24f)
                    reflectiveQuadTo(19.32f, 22.2f)
                    reflectiveQuadTo(17.09f, 21.28f)
                    reflectiveQuadTo(16.17f, 19.05f)
                    quadToRelative(0f, -1f, 0.56f, -1.8f)
                    reflectiveQuadToRelative(1.44f, -1.13f)
                    verticalLineToRelative(-2.1f)
                    quadToRelative(0f, -0.37f, -0.25f, -0.63f)
                    reflectiveQuadTo(17.29f, 13.14f)
                    horizontalLineTo(13.13f)
                    verticalLineToRelative(2.97f)
                    quadToRelative(0.89f, 0.33f, 1.46f, 1.13f)
                    reflectiveQuadToRelative(0.57f, 1.81f)
                    quadToRelative(0f, 1.31f, -0.92f, 2.24f)
                    reflectiveQuadTo(12f, 22.2f)
                    reflectiveQuadTo(9.76f, 21.28f)
                    reflectiveQuadTo(8.84f, 19.05f)
                    quadToRelative(0f, -1.01f, 0.57f, -1.8f)
                    reflectiveQuadToRelative(1.45f, -1.13f)
                    verticalLineTo(13.14f)
                    horizontalLineTo(6.71f)
                    quadToRelative(-0.37f, 0f, -0.63f, 0.25f)
                    reflectiveQuadTo(5.83f, 14.02f)
                    verticalLineToRelative(2.1f)
                    quadToRelative(0.88f, 0.34f, 1.44f, 1.13f)
                    reflectiveQuadToRelative(0.56f, 1.8f)
                    quadToRelative(0f, 1.31f, -0.92f, 2.24f)
                    reflectiveQuadTo(4.68f, 22.2f)
                    close()
                    moveToRelative(0f, -2.22f)
                    quadToRelative(0.4f, 0f, 0.67f, -0.27f)
                    reflectiveQuadTo(5.62f, 19.05f)
                    reflectiveQuadTo(5.35f, 18.38f)
                    reflectiveQuadTo(4.68f, 18.11f)
                    reflectiveQuadTo(4.01f, 18.38f)
                    reflectiveQuadTo(3.74f, 19.05f)
                    reflectiveQuadToRelative(0.27f, 0.67f)
                    reflectiveQuadToRelative(0.67f, 0.27f)
                    close()
                    moveToRelative(7.32f, 0f)
                    quadToRelative(0.4f, 0f, 0.67f, -0.27f)
                    reflectiveQuadToRelative(0.27f, -0.67f)
                    reflectiveQuadTo(12.67f, 18.38f)
                    reflectiveQuadTo(12f, 18.11f)
                    reflectiveQuadToRelative(-0.67f, 0.27f)
                    reflectiveQuadToRelative(-0.27f, 0.67f)
                    reflectiveQuadToRelative(0.27f, 0.67f)
                    reflectiveQuadTo(12f, 19.99f)
                    close()
                    moveToRelative(7.32f, 0f)
                    quadToRelative(0.4f, 0f, 0.67f, -0.27f)
                    reflectiveQuadToRelative(0.27f, -0.67f)
                    reflectiveQuadTo(19.99f, 18.38f)
                    reflectiveQuadTo(19.32f, 18.11f)
                    reflectiveQuadToRelative(-0.67f, 0.27f)
                    reflectiveQuadToRelative(-0.27f, 0.67f)
                    reflectiveQuadToRelative(0.27f, 0.67f)
                    reflectiveQuadToRelative(0.67f, 0.27f)
                    close()
                    moveTo(12f, 5.89f)
                    quadToRelative(0.4f, 0f, 0.67f, -0.27f)
                    reflectiveQuadTo(12.94f, 4.95f)
                    reflectiveQuadTo(12.67f, 4.28f)
                    reflectiveQuadTo(12f, 4.01f)
                    reflectiveQuadTo(11.33f, 4.28f)
                    reflectiveQuadTo(11.06f, 4.95f)
                    reflectiveQuadToRelative(0.27f, 0.67f)
                    reflectiveQuadTo(12f, 5.89f)
                    close()
                }
            }.build()
            return _graph2!!
        }

    val CellTower: ImageVector
        get() {
            if (_cellTower != null) return _cellTower!!
            _cellTower = ImageVector.Builder(
                name = "cell_tower",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(4.74f, 17.26f)
                    quadTo(3.3f, 15.73f, 2.53f, 13.86f)
                    reflectiveQuadTo(1.77f, 10f)
                    reflectiveQuadTo(2.53f, 6.14f)
                    reflectiveQuadTo(4.74f, 2.74f)
                    lineTo(6.05f, 4.05f)
                    quadTo(4.83f, 5.27f, 4.23f, 6.84f)
                    reflectiveQuadTo(3.62f, 10f)
                    reflectiveQuadToRelative(0.61f, 3.16f)
                    reflectiveQuadToRelative(1.83f, 2.78f)
                    lineTo(4.74f, 17.26f)
                    close()
                    moveTo(7.23f, 14.77f)
                    quadToRelative(-1f, -1f, -1.51f, -2.21f)
                    reflectiveQuadTo(5.2f, 10f)
                    quadTo(5.2f, 8.71f, 5.71f, 7.47f)
                    reflectiveQuadTo(7.23f, 5.23f)
                    lineToRelative(1.3f, 1.3f)
                    quadTo(7.77f, 7.22f, 7.41f, 8.13f)
                    reflectiveQuadTo(7.05f, 10f)
                    quadToRelative(0f, 0.89f, 0.36f, 1.8f)
                    reflectiveQuadToRelative(1.12f, 1.67f)
                    lineToRelative(-1.3f, 1.3f)
                    close()
                    moveTo(6.91f, 21.95f)
                    lineToRelative(3.42f, -9.93f)
                    quadTo(9.9f, 11.67f, 9.63f, 11.15f)
                    reflectiveQuadTo(9.36f, 10f)
                    quadToRelative(0f, -1.1f, 0.77f, -1.87f)
                    reflectiveQuadTo(12f, 7.36f)
                    reflectiveQuadToRelative(1.87f, 0.77f)
                    reflectiveQuadTo(14.64f, 10f)
                    quadToRelative(0f, 0.64f, -0.27f, 1.15f)
                    reflectiveQuadToRelative(-0.69f, 0.88f)
                    lineToRelative(3.42f, 9.93f)
                    horizontalLineTo(14.95f)
                    lineToRelative(-0.67f, -2f)
                    horizontalLineTo(9.73f)
                    lineToRelative(-0.69f, 2f)
                    horizontalLineTo(6.91f)
                    close()
                    moveToRelative(3.5f, -4f)
                    horizontalLineToRelative(3.17f)
                    lineTo(12f, 13.3f)
                    lineToRelative(-1.59f, 4.65f)
                    close()
                    moveToRelative(6.36f, -3.18f)
                    lineToRelative(-1.3f, -1.3f)
                    quadToRelative(0.76f, -0.69f, 1.12f, -1.6f)
                    reflectiveQuadTo(16.95f, 10f)
                    quadToRelative(0f, -0.89f, -0.36f, -1.8f)
                    reflectiveQuadTo(15.47f, 6.53f)
                    lineToRelative(1.3f, -1.3f)
                    quadToRelative(1.01f, 1.01f, 1.49f, 2.24f)
                    reflectiveQuadTo(18.8f, 10f)
                    quadToRelative(0f, 1.29f, -0.51f, 2.53f)
                    reflectiveQuadToRelative(-1.52f, 2.24f)
                    close()
                    moveToRelative(2.48f, 2.48f)
                    lineTo(17.95f, 15.95f)
                    quadToRelative(1.22f, -1.22f, 1.83f, -2.78f)
                    reflectiveQuadTo(20.38f, 10f)
                    reflectiveQuadTo(19.77f, 6.84f)
                    reflectiveQuadTo(17.95f, 4.05f)
                    lineTo(19.26f, 2.74f)
                    quadToRelative(1.46f, 1.54f, 2.22f, 3.4f)
                    reflectiveQuadTo(22.23f, 10f)
                    reflectiveQuadToRelative(-0.72f, 3.86f)
                    reflectiveQuadToRelative(-2.25f, 3.4f)
                    close()
                }
            }.build()
            return _cellTower!!
        }

    val SmartToy: ImageVector
        get() {
            if (_smartToy != null) return _smartToy!!
            _smartToy = ImageVector.Builder(
                name = "smart_toy",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(3.81f, 15f)
                    quadTo(2.56f, 15f, 1.69f, 14.13f)
                    reflectiveQuadTo(0.81f, 12f)
                    reflectiveQuadTo(1.69f, 9.88f)
                    reflectiveQuadTo(3.81f, 9f)
                    verticalLineTo(6.81f)
                    quadTo(3.81f, 5.99f, 4.4f, 5.4f)
                    reflectiveQuadTo(5.81f, 4.81f)
                    horizontalLineTo(9f)
                    quadTo(9f, 3.56f, 9.88f, 2.69f)
                    reflectiveQuadTo(12f, 1.81f)
                    reflectiveQuadToRelative(2.13f, 0.88f)
                    reflectiveQuadTo(15f, 4.81f)
                    horizontalLineToRelative(3.19f)
                    quadToRelative(0.82f, 0f, 1.41f, 0.59f)
                    reflectiveQuadToRelative(0.59f, 1.41f)
                    verticalLineTo(9f)
                    quadToRelative(1.25f, 0f, 2.13f, 0.88f)
                    reflectiveQuadTo(23.19f, 12f)
                    reflectiveQuadToRelative(-0.88f, 2.13f)
                    reflectiveQuadTo(20.19f, 15f)
                    verticalLineToRelative(4.19f)
                    quadToRelative(0f, 0.82f, -0.59f, 1.41f)
                    reflectiveQuadToRelative(-1.41f, 0.59f)
                    horizontalLineTo(5.81f)
                    quadTo(4.99f, 21.19f, 4.4f, 20.6f)
                    reflectiveQuadTo(3.81f, 19.19f)
                    verticalLineTo(15f)
                    close()
                    moveToRelative(6.33f, -2.49f)
                    quadToRelative(0.45f, -0.45f, 0.45f, -1.1f)
                    reflectiveQuadToRelative(-0.45f, -1.1f)
                    reflectiveQuadTo(9.05f, 9.86f)
                    reflectiveQuadToRelative(-1.1f, 0.45f)
                    reflectiveQuadTo(7.5f, 11.41f)
                    reflectiveQuadToRelative(0.45f, 1.1f)
                    reflectiveQuadToRelative(1.1f, 0.45f)
                    reflectiveQuadToRelative(1.1f, -0.45f)
                    close()
                    moveToRelative(5.91f, 0f)
                    quadToRelative(0.45f, -0.45f, 0.45f, -1.1f)
                    reflectiveQuadToRelative(-0.45f, -1.1f)
                    reflectiveQuadTo(14.95f, 9.86f)
                    reflectiveQuadToRelative(-1.1f, 0.45f)
                    reflectiveQuadToRelative(-0.45f, 1.1f)
                    reflectiveQuadToRelative(0.45f, 1.1f)
                    reflectiveQuadToRelative(1.1f, 0.45f)
                    reflectiveQuadToRelative(1.1f, -0.45f)
                    close()
                    moveTo(8.09f, 17f)
                    horizontalLineToRelative(7.82f)
                    verticalLineTo(14.91f)
                    horizontalLineTo(8.09f)
                    verticalLineTo(17f)
                    close()
                    moveToRelative(-2f, 1.91f)
                    horizontalLineTo(17.91f)
                    verticalLineTo(7.09f)
                    horizontalLineTo(6.09f)
                    verticalLineTo(18.91f)
                    close()
                    moveTo(12f, 13f)
                    close()
                }
            }.build()
            return _smartToy!!
        }

    val Dns: ImageVector
        get() {
            if (_dns != null) return _dns!!
            _dns = ImageVector.Builder(
                name = "dns",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(7.5f, 5.76f)
                    quadTo(6.88f, 5.76f, 6.44f, 6.2f)
                    reflectiveQuadTo(6f, 7.26f)
                    reflectiveQuadTo(6.44f, 8.32f)
                    reflectiveQuadTo(7.5f, 8.76f)
                    reflectiveQuadTo(8.56f, 8.32f)
                    reflectiveQuadTo(9f, 7.26f)
                    reflectiveQuadTo(8.56f, 6.2f)
                    reflectiveQuadTo(7.5f, 5.76f)
                    close()
                    moveToRelative(0f, 10.41f)
                    quadToRelative(-0.63f, 0f, -1.06f, 0.44f)
                    reflectiveQuadTo(6f, 17.67f)
                    reflectiveQuadToRelative(0.44f, 1.06f)
                    reflectiveQuadTo(7.5f, 19.17f)
                    reflectiveQuadTo(8.56f, 18.73f)
                    reflectiveQuadTo(9f, 17.67f)
                    reflectiveQuadTo(8.56f, 16.6f)
                    reflectiveQuadTo(7.5f, 16.17f)
                    close()
                    moveTo(3.93f, 2.56f)
                    horizontalLineTo(20.07f)
                    quadToRelative(0.48f, 0f, 0.81f, 0.33f)
                    reflectiveQuadTo(21.2f, 3.71f)
                    verticalLineToRelative(7.08f)
                    quadToRelative(0f, 0.5f, -0.33f, 0.84f)
                    reflectiveQuadToRelative(-0.81f, 0.34f)
                    horizontalLineTo(3.93f)
                    quadToRelative(-0.48f, 0f, -0.81f, -0.34f)
                    reflectiveQuadTo(2.8f, 10.79f)
                    verticalLineTo(3.71f)
                    quadTo(2.8f, 3.22f, 3.12f, 2.89f)
                    reflectiveQuadTo(3.93f, 2.56f)
                    close()
                    moveTo(5.07f, 4.83f)
                    verticalLineTo(9.69f)
                    horizontalLineTo(18.93f)
                    verticalLineTo(4.83f)
                    horizontalLineTo(5.07f)
                    close()
                    moveTo(3.93f, 12.96f)
                    horizontalLineTo(20.07f)
                    quadToRelative(0.48f, 0f, 0.81f, 0.34f)
                    reflectiveQuadToRelative(0.33f, 0.84f)
                    verticalLineToRelative(7.08f)
                    quadToRelative(0f, 0.49f, -0.33f, 0.81f)
                    reflectiveQuadToRelative(-0.81f, 0.33f)
                    horizontalLineTo(3.93f)
                    quadToRelative(-0.48f, 0f, -0.81f, -0.33f)
                    reflectiveQuadTo(2.8f, 21.22f)
                    verticalLineTo(14.14f)
                    quadToRelative(0f, -0.5f, 0.33f, -0.84f)
                    reflectiveQuadTo(3.93f, 12.96f)
                    close()
                    moveToRelative(1.14f, 2.28f)
                    verticalLineToRelative(4.85f)
                    horizontalLineTo(18.93f)
                    verticalLineTo(15.24f)
                    horizontalLineTo(5.07f)
                    close()
                    moveToRelative(0f, -10.41f)
                    verticalLineTo(9.69f)
                    verticalLineTo(4.83f)
                    close()
                    moveToRelative(0f, 10.41f)
                    verticalLineToRelative(4.85f)
                    verticalLineTo(15.24f)
                    close()
                }
            }.build()
            return _dns!!
        }

    val Route: ImageVector
        get() {
            if (_route != null) return _route!!
            _route = ImageVector.Builder(
                name = "route",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(5.91f, 19.9f)
                    quadTo(4.68f, 18.67f, 4.68f, 16.91f)
                    verticalLineToRelative(-8f)
                    quadTo(3.8f, 8.57f, 3.24f, 7.78f)
                    reflectiveQuadTo(2.68f, 6f)
                    quadToRelative(0f, -1.31f, 0.92f, -2.22f)
                    reflectiveQuadTo(5.82f, 2.86f)
                    reflectiveQuadTo(8.04f, 3.78f)
                    reflectiveQuadTo(8.95f, 6f)
                    quadToRelative(0f, 1f, -0.56f, 1.78f)
                    reflectiveQuadTo(6.95f, 8.91f)
                    verticalLineToRelative(8f)
                    quadToRelative(0f, 0.81f, 0.57f, 1.38f)
                    reflectiveQuadToRelative(1.39f, 0.57f)
                    reflectiveQuadToRelative(1.38f, -0.57f)
                    reflectiveQuadToRelative(0.57f, -1.38f)
                    verticalLineTo(7.09f)
                    quadToRelative(0f, -1.76f, 1.23f, -2.99f)
                    reflectiveQuadToRelative(3f, -1.23f)
                    reflectiveQuadToRelative(3f, 1.23f)
                    reflectiveQuadToRelative(1.23f, 2.99f)
                    verticalLineToRelative(8f)
                    quadToRelative(0.88f, 0.35f, 1.44f, 1.13f)
                    reflectiveQuadTo(21.32f, 18f)
                    quadToRelative(0f, 1.3f, -0.91f, 2.22f)
                    reflectiveQuadToRelative(-2.22f, 0.92f)
                    reflectiveQuadTo(15.96f, 20.22f)
                    reflectiveQuadTo(15.05f, 18f)
                    quadToRelative(0f, -1f, 0.56f, -1.79f)
                    reflectiveQuadToRelative(1.44f, -1.12f)
                    verticalLineToRelative(-8f)
                    quadToRelative(0f, -0.81f, -0.57f, -1.38f)
                    reflectiveQuadTo(15.09f, 5.14f)
                    reflectiveQuadTo(13.71f, 5.71f)
                    reflectiveQuadTo(13.14f, 7.09f)
                    verticalLineToRelative(9.82f)
                    quadToRelative(0f, 1.76f, -1.23f, 2.99f)
                    reflectiveQuadTo(8.91f, 21.14f)
                    reflectiveQuadToRelative(-3f, -1.23f)
                    close()
                    moveTo(5.82f, 6.95f)
                    quadToRelative(0.41f, 0f, 0.68f, -0.27f)
                    reflectiveQuadTo(6.77f, 6f)
                    reflectiveQuadTo(6.5f, 5.32f)
                    reflectiveQuadTo(5.82f, 5.05f)
                    reflectiveQuadTo(5.14f, 5.32f)
                    reflectiveQuadTo(4.86f, 6f)
                    reflectiveQuadTo(5.14f, 6.68f)
                    reflectiveQuadTo(5.82f, 6.95f)
                    close()
                    moveToRelative(12.37f, 12f)
                    quadToRelative(0.4f, 0f, 0.68f, -0.27f)
                    reflectiveQuadTo(19.14f, 18f)
                    reflectiveQuadTo(18.86f, 17.32f)
                    reflectiveQuadTo(18.19f, 17.05f)
                    reflectiveQuadToRelative(-0.68f, 0.27f)
                    reflectiveQuadTo(17.23f, 18f)
                    reflectiveQuadToRelative(0.28f, 0.68f)
                    reflectiveQuadToRelative(0.68f, 0.28f)
                    close()
                    moveTo(5.82f, 6f)
                    close()
                    moveTo(18.19f, 18f)
                    close()
                }
            }.build()
            return _route!!
        }

    val Security: ImageVector
        get() {
            if (_security != null) return _security!!
            _security = ImageVector.Builder(
                name = "security",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(12f, 22.21f)
                    quadTo(8.44f, 21.32f, 6.12f, 18.15f)
                    reflectiveQuadTo(3.8f, 11.1f)
                    verticalLineTo(4.86f)
                    lineTo(12f, 1.79f)
                    lineToRelative(8.2f, 3.07f)
                    verticalLineTo(11.1f)
                    quadToRelative(0f, 3.87f, -2.32f, 7.05f)
                    reflectiveQuadTo(12f, 22.21f)
                    close()
                    moveToRelative(0f, -2.38f)
                    quadToRelative(2.38f, -0.79f, 3.99f, -2.96f)
                    reflectiveQuadTo(17.88f, 12f)
                    horizontalLineTo(12f)
                    verticalLineTo(4.21f)
                    lineTo(6.07f, 6.43f)
                    verticalLineTo(11.1f)
                    quadToRelative(0f, 0.26f, 0f, 0.45f)
                    reflectiveQuadTo(6.12f, 12f)
                    horizontalLineTo(12f)
                    verticalLineToRelative(7.83f)
                    close()
                }
            }.build()
            return _security!!
        }

    val ContentPasteSearch: ImageVector
        get() {
            if (_contentPasteSearch != null) return _contentPasteSearch!!
            _contentPasteSearch = ImageVector.Builder(
                name = "content_paste_search",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(20.61f, 22.2f)
                    lineTo(17.94f, 19.54f)
                    quadToRelative(-0.55f, 0.31f, -1.14f, 0.49f)
                    reflectiveQuadTo(15.57f, 20.2f)
                    quadToRelative(-1.93f, 0f, -3.28f, -1.35f)
                    reflectiveQuadTo(10.93f, 15.57f)
                    reflectiveQuadToRelative(1.35f, -3.29f)
                    reflectiveQuadToRelative(3.29f, -1.35f)
                    reflectiveQuadToRelative(3.29f, 1.35f)
                    reflectiveQuadToRelative(1.35f, 3.28f)
                    quadToRelative(0f, 0.64f, -0.18f, 1.23f)
                    reflectiveQuadToRelative(-0.49f, 1.14f)
                    lineToRelative(2.66f, 2.66f)
                    lineToRelative(-1.6f, 1.6f)
                    close()
                    moveTo(17.24f, 17.24f)
                    quadToRelative(0.69f, -0.68f, 0.69f, -1.68f)
                    reflectiveQuadTo(17.24f, 13.89f)
                    reflectiveQuadTo(15.57f, 13.2f)
                    reflectiveQuadToRelative(-1.68f, 0.68f)
                    reflectiveQuadTo(13.2f, 15.56f)
                    reflectiveQuadToRelative(0.68f, 1.68f)
                    reflectiveQuadToRelative(1.68f, 0.69f)
                    reflectiveQuadToRelative(1.68f, -0.68f)
                    close()
                    moveTo(21.2f, 9.95f)
                    horizontalLineTo(18.93f)
                    verticalLineTo(5.07f)
                    horizontalLineTo(16.97f)
                    verticalLineToRelative(3.1f)
                    horizontalLineTo(7.03f)
                    verticalLineTo(5.07f)
                    horizontalLineTo(5.07f)
                    verticalLineTo(18.93f)
                    horizontalLineTo(9.95f)
                    verticalLineTo(21.2f)
                    horizontalLineTo(5.07f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(2.8f, 18.93f)
                    verticalLineTo(5.07f)
                    quadTo(2.8f, 4.13f, 3.47f, 3.47f)
                    reflectiveQuadTo(5.07f, 2.8f)
                    horizontalLineTo(9.02f)
                    quadTo(9.33f, 1.9f, 10.17f, 1.34f)
                    reflectiveQuadTo(12f, 0.77f)
                    quadToRelative(1.03f, 0f, 1.86f, 0.57f)
                    reflectiveQuadTo(15.01f, 2.8f)
                    horizontalLineToRelative(3.92f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadTo(21.2f, 5.07f)
                    verticalLineTo(9.95f)
                    close()
                    moveTo(12.71f, 4.69f)
                    quadTo(13f, 4.41f, 13f, 3.98f)
                    reflectiveQuadTo(12.71f, 3.27f)
                    reflectiveQuadTo(12f, 2.98f)
                    reflectiveQuadTo(11.29f, 3.27f)
                    reflectiveQuadTo(11f, 3.98f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadTo(12f, 4.98f)
                    reflectiveQuadTo(12.71f, 4.69f)
                    close()
                }
            }.build()
            return _contentPasteSearch!!
        }

    val PersonPlay: ImageVector
        get() {
            if (_personPlay != null) return _personPlay!!
            _personPlay = ImageVector.Builder(
                name = "person_play",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(fill = SolidColor(Color.Black), stroke = null, pathFillType = PathFillType.NonZero) {
                    moveTo(5.23f, 12.51f)
                    lineTo(1.22f, 8.5f)
                    lineTo(5.23f, 4.49f)
                    lineTo(9.24f, 8.5f)
                    lineTo(5.23f, 12.51f)
                    close()
                    moveTo(8.89f, 22.2f)
                    verticalLineTo(17.25f)
                    quadTo(7.37f, 17.13f, 5.88f, 16.89f)
                    reflectiveQuadTo(2.92f, 16.25f)
                    lineTo(3.46f, 14.09f)
                    quadToRelative(2.11f, 0.57f, 4.23f, 0.79f)
                    reflectiveQuadTo(12f, 15.1f)
                    reflectiveQuadToRelative(4.31f, -0.22f)
                    reflectiveQuadToRelative(4.24f, -0.79f)
                    lineToRelative(0.54f, 2.16f)
                    quadToRelative(-1.47f, 0.39f, -2.97f, 0.63f)
                    reflectiveQuadToRelative(-3.01f, 0.37f)
                    verticalLineTo(22.2f)
                    horizontalLineTo(8.89f)
                    close()
                    moveTo(5.23f, 9.49f)
                    lineTo(6.22f, 8.5f)
                    lineTo(5.23f, 7.51f)
                    lineTo(4.24f, 8.5f)
                    lineTo(5.23f, 9.49f)
                    close()
                    moveTo(9.82f, 6.01f)
                    quadTo(8.92f, 5.11f, 8.92f, 3.83f)
                    reflectiveQuadTo(9.82f, 1.65f)
                    reflectiveQuadTo(12f, 0.75f)
                    reflectiveQuadToRelative(2.18f, 0.9f)
                    reflectiveQuadToRelative(0.9f, 2.18f)
                    reflectiveQuadToRelative(-0.9f, 2.18f)
                    reflectiveQuadTo(12f, 6.91f)
                    reflectiveQuadTo(9.82f, 6.01f)
                    close()
                    moveToRelative(0.7f, 7.47f)
                    quadTo(9.91f, 12.87f, 9.91f, 12.01f)
                    reflectiveQuadToRelative(0.61f, -1.48f)
                    reflectiveQuadTo(12f, 9.92f)
                    reflectiveQuadToRelative(1.48f, 0.61f)
                    reflectiveQuadToRelative(0.61f, 1.48f)
                    reflectiveQuadToRelative(-0.61f, 1.48f)
                    reflectiveQuadTo(12f, 14.1f)
                    reflectiveQuadTo(10.52f, 13.48f)
                    close()
                    moveTo(12.66f, 4.49f)
                    quadTo(12.92f, 4.22f, 12.92f, 3.83f)
                    reflectiveQuadTo(12.66f, 3.18f)
                    reflectiveQuadTo(12f, 2.91f)
                    reflectiveQuadTo(11.34f, 3.18f)
                    reflectiveQuadTo(11.08f, 3.83f)
                    reflectiveQuadToRelative(0.27f, 0.66f)
                    reflectiveQuadTo(12f, 4.75f)
                    reflectiveQuadTo(12.66f, 4.49f)
                    close()
                    moveToRelative(4.54f, 7.59f)
                    lineTo(15.46f, 9f)
                    lineTo(17.2f, 5.92f)
                    horizontalLineToRelative(3.49f)
                    lineTo(22.43f, 9f)
                    lineToRelative(-1.74f, 3.08f)
                    horizontalLineTo(17.2f)
                    close()
                    moveTo(18.44f, 9.92f)
                    horizontalLineToRelative(1.01f)
                    lineTo(19.96f, 9f)
                    lineTo(19.45f, 8.08f)
                    horizontalLineTo(18.44f)
                    lineTo(17.93f, 9f)
                    lineToRelative(0.51f, 0.92f)
                    close()
                    moveTo(5.23f, 8.5f)
                    close()
                    moveTo(12f, 3.83f)
                    close()
                    moveTo(18.95f, 9f)
                    close()
                }
            }.build()
            return _personPlay!!
        }

    val AddTask: ImageVector
        get() {
            if (_addTask != null) return _addTask!!
            _addTask = ImageVector.Builder(
                name = "add_task",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(fill = SolidColor(Color.Black), stroke = null, pathFillType = PathFillType.NonZero) {
                    moveTo(18.05f, 22.2f)
                    verticalLineToRelative(-3f)
                    horizontalLineToRelative(-3f)
                    verticalLineTo(17.05f)
                    horizontalLineToRelative(3f)
                    verticalLineToRelative(-3f)
                    horizontalLineTo(20.2f)
                    verticalLineToRelative(3f)
                    horizontalLineToRelative(3f)
                    verticalLineTo(19.2f)
                    horizontalLineToRelative(-3f)
                    verticalLineToRelative(3f)
                    horizontalLineTo(18.05f)
                    close()
                    moveTo(9.41f, 15.53f)
                    quadToRelative(0.49f, 0.48f, 1.16f, 0.48f)
                    reflectiveQuadToRelative(1.16f, -0.48f)
                    lineToRelative(5.4f, -5.34f)
                    quadToRelative(0.34f, -0.34f, 0.34f, -0.8f)
                    reflectiveQuadTo(17.12f, 8.61f)
                    quadTo(16.78f, 8.28f, 16.32f, 8.28f)
                    reflectiveQuadTo(15.51f, 8.61f)
                    lineToRelative(-4.96f, 4.9f)
                    lineTo(8.47f, 11.46f)
                    quadTo(8.13f, 11.12f, 7.67f, 11.12f)
                    reflectiveQuadTo(6.88f, 11.46f)
                    reflectiveQuadToRelative(-0.34f, 0.8f)
                    reflectiveQuadToRelative(0.33f, 0.79f)
                    lineToRelative(2.53f, 2.49f)
                    close()
                    moveTo(9.82f, 20.2f)
                    quadToRelative(-3.45f, 0f, -5.88f, -2.38f)
                    reflectiveQuadTo(1.52f, 12f)
                    reflectiveQuadTo(3.94f, 6.18f)
                    reflectiveQuadTo(9.82f, 3.8f)
                    horizontalLineToRelative(4.34f)
                    quadToRelative(3.46f, 0f, 5.88f, 2.38f)
                    reflectiveQuadTo(22.46f, 12f)
                    quadToRelative(-0.57f, 0f, -1.12f, 0f)
                    reflectiveQuadToRelative(-1.16f, 0f)
                    quadToRelative(0f, -2.48f, -1.78f, -4.21f)
                    reflectiveQuadTo(14.14f, 6.07f)
                    horizontalLineTo(9.84f)
                    quadToRelative(-2.49f, 0f, -4.27f, 1.72f)
                    reflectiveQuadTo(3.79f, 12f)
                    reflectiveQuadToRelative(1.78f, 4.21f)
                    reflectiveQuadToRelative(4.27f, 1.72f)
                    horizontalLineToRelative(3.19f)
                    quadToRelative(0f, 0.59f, 0f, 1.16f)
                    reflectiveQuadToRelative(0f, 1.11f)
                    horizontalLineTo(9.82f)
                    close()
                    moveTo(12f, 12f)
                    close()
                }
            }.build()
            return _addTask!!
        }

    val HardDisk: ImageVector
        get() {
            if (_hardDisk != null) return _hardDisk!!
            _hardDisk = ImageVector.Builder(
                name = "hard_disk",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(fill = SolidColor(Color.Black), stroke = null, pathFillType = PathFillType.NonZero) {
                    moveTo(6.07f, 22.2f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(3.8f, 19.93f)
                    verticalLineTo(4.07f)
                    quadTo(3.8f, 3.13f, 4.46f, 2.46f)
                    reflectiveQuadTo(6.07f, 1.8f)
                    horizontalLineTo(17.93f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadTo(20.2f, 4.07f)
                    verticalLineTo(19.93f)
                    quadToRelative(0f, 0.94f, -0.67f, 1.61f)
                    reflectiveQuadTo(17.93f, 22.2f)
                    horizontalLineTo(6.07f)
                    close()
                    moveToRelative(0f, -2.28f)
                    horizontalLineTo(17.93f)
                    verticalLineTo(4.07f)
                    horizontalLineTo(6.07f)
                    verticalLineTo(19.93f)
                    close()
                    moveTo(7.95f, 18.05f)
                    horizontalLineToRelative(8.11f)
                    verticalLineTo(15.84f)
                    horizontalLineTo(7.95f)
                    verticalLineToRelative(2.22f)
                    close()
                    moveTo(12f, 14.04f)
                    quadToRelative(1.67f, 0f, 2.86f, -1.18f)
                    reflectiveQuadTo(16.05f, 9.99f)
                    reflectiveQuadTo(14.86f, 7.13f)
                    reflectiveQuadTo(12f, 5.95f)
                    reflectiveQuadTo(9.14f, 7.13f)
                    reflectiveQuadTo(7.95f, 9.99f)
                    reflectiveQuadToRelative(1.19f, 2.86f)
                    reflectiveQuadTo(12f, 14.04f)
                    close()
                    moveToRelative(0f, -3.04f)
                    quadToRelative(-0.42f, 0f, -0.71f, -0.29f)
                    reflectiveQuadTo(11f, 9.99f)
                    reflectiveQuadTo(11.29f, 9.28f)
                    reflectiveQuadTo(12f, 8.99f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    reflectiveQuadTo(13f, 9.99f)
                    reflectiveQuadToRelative(-0.29f, 0.71f)
                    reflectiveQuadTo(12f, 10.99f)
                    close()
                    moveToRelative(0f, -1f)
                    close()
                }
            }.build()
            return _hardDisk!!
        }

    val Backup: ImageVector
        get() {
            if (_backup != null) return _backup!!
            _backup = ImageVector.Builder(
                name = "backup",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(fill = SolidColor(Color.Black), stroke = null, pathFillType = PathFillType.NonZero) {
                    moveTo(6.52f, 20.2f)
                    quadToRelative(-2.36f, 0f, -4.03f, -1.63f)
                    reflectiveQuadTo(0.81f, 14.59f)
                    quadTo(0.81f, 12.58f, 2f, 11f)
                    reflectiveQuadTo(5.12f, 8.98f)
                    quadTo(5.79f, 6.66f, 7.69f, 5.23f)
                    reflectiveQuadTo(12f, 3.8f)
                    quadToRelative(2.95f, 0f, 5.03f, 2.04f)
                    reflectiveQuadToRelative(2.14f, 4.99f)
                    quadToRelative(1.74f, 0.27f, 2.88f, 1.6f)
                    reflectiveQuadToRelative(1.13f, 3.09f)
                    quadToRelative(0f, 1.95f, -1.38f, 3.32f)
                    reflectiveQuadTo(18.48f, 20.2f)
                    horizontalLineTo(13.23f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(10.95f, 17.93f)
                    verticalLineTo(13.14f)
                    lineToRelative(-1.64f, 1.6f)
                    lineTo(7.84f, 13.29f)
                    lineTo(12f, 9.13f)
                    lineToRelative(4.16f, 4.16f)
                    lineToRelative(-1.47f, 1.46f)
                    lineToRelative(-1.64f, -1.6f)
                    verticalLineToRelative(4.79f)
                    horizontalLineToRelative(5.43f)
                    quadToRelative(1.01f, 0f, 1.72f, -0.71f)
                    reflectiveQuadTo(20.91f, 15.5f)
                    reflectiveQuadTo(20.2f, 13.78f)
                    reflectiveQuadTo(18.48f, 13.07f)
                    horizontalLineTo(16.91f)
                    verticalLineTo(10.98f)
                    quadToRelative(0f, -2.04f, -1.44f, -3.47f)
                    reflectiveQuadTo(12f, 6.07f)
                    quadToRelative(-2.05f, 0f, -3.48f, 1.47f)
                    reflectiveQuadTo(7.09f, 11.07f)
                    horizontalLineTo(6.52f)
                    quadToRelative(-1.42f, 0f, -2.42f, 1f)
                    reflectiveQuadToRelative(-1f, 2.42f)
                    reflectiveQuadToRelative(1f, 2.42f)
                    reflectiveQuadToRelative(2.42f, 1f)
                    horizontalLineTo(8.95f)
                    verticalLineTo(20.2f)
                    horizontalLineTo(6.52f)
                    close()
                    moveTo(12f, 13.14f)
                    close()
                }
            }.build()
            return _backup!!
        }

    val Power: ImageVector
        get() {
            if (_power != null) return _power!!
            _power = ImageVector.Builder(
                name = "power",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(fill = SolidColor(Color.Black), stroke = null, pathFillType = PathFillType.NonZero) {
                    moveTo(11.5f, 18.93f)
                    horizontalLineToRelative(1f)
                    verticalLineTo(17.05f)
                    lineToRelative(3.43f, -3.43f)
                    verticalLineTo(9.07f)
                    horizontalLineTo(8.07f)
                    verticalLineToRelative(4.55f)
                    lineToRelative(3.43f, 3.43f)
                    verticalLineToRelative(1.88f)
                    close()
                    moveTo(9.22f, 21.2f)
                    verticalLineTo(18.01f)
                    lineTo(5.8f, 14.58f)
                    verticalLineTo(9.07f)
                    quadTo(5.8f, 8.13f, 6.46f, 7.46f)
                    reflectiveQuadTo(8.07f, 6.79f)
                    horizontalLineTo(9.02f)
                    lineTo(7.88f, 7.92f)
                    verticalLineTo(2.8f)
                    horizontalLineToRelative(2.28f)
                    verticalLineToRelative(4f)
                    horizontalLineToRelative(3.69f)
                    verticalLineToRelative(-4f)
                    horizontalLineToRelative(2.28f)
                    verticalLineTo(7.92f)
                    lineTo(14.98f, 6.79f)
                    horizontalLineToRelative(0.95f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadTo(18.2f, 9.07f)
                    verticalLineToRelative(5.51f)
                    lineToRelative(-3.43f, 3.43f)
                    verticalLineTo(21.2f)
                    horizontalLineTo(9.22f)
                    close()
                    moveTo(12f, 14f)
                    close()
                }
            }.build()
            return _power!!
        }

    val ManageAccounts: ImageVector
        get() {
            if (_manageAccounts != null) return _manageAccounts!!
            _manageAccounts = ImageVector.Builder(
                name = "manage_accounts",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(fill = SolidColor(Color.Black), stroke = null, pathFillType = PathFillType.NonZero) {
                    moveTo(7.03f, 10.67f)
                    quadTo(5.8f, 9.43f, 5.8f, 7.7f)
                    reflectiveQuadTo(7.03f, 4.73f)
                    reflectiveQuadTo(10f, 3.5f)
                    reflectiveQuadToRelative(2.97f, 1.23f)
                    reflectiveQuadTo(14.2f, 7.7f)
                    reflectiveQuadToRelative(-1.23f, 2.97f)
                    reflectiveQuadTo(10f, 11.9f)
                    reflectiveQuadTo(7.03f, 10.67f)
                    close()
                    moveTo(1.8f, 20.3f)
                    verticalLineTo(17.29f)
                    quadToRelative(0f, -0.91f, 0.48f, -1.68f)
                    reflectiveQuadTo(3.51f, 14.47f)
                    quadTo(4.79f, 13.82f, 6.43f, 13.36f)
                    reflectiveQuadTo(10f, 12.9f)
                    quadToRelative(0.2f, 0f, 0.4f, 0f)
                    reflectiveQuadToRelative(0.37f, 0.05f)
                    quadToRelative(-0.21f, 0.45f, -0.39f, 1.06f)
                    reflectiveQuadToRelative(-0.27f, 1.17f)
                    horizontalLineToRelative(-0.1f)
                    quadToRelative(-1.73f, 0f, -3.13f, 0.44f)
                    reflectiveQuadTo(4.57f, 16.49f)
                    quadTo(4.35f, 16.61f, 4.21f, 16.83f)
                    reflectiveQuadTo(4.07f, 17.32f)
                    verticalLineToRelative(0.71f)
                    horizontalLineToRelative(6.22f)
                    quadToRelative(0.16f, 0.59f, 0.47f, 1.19f)
                    reflectiveQuadToRelative(0.65f, 1.08f)
                    horizontalLineTo(1.8f)
                    close()
                    moveToRelative(14.29f, 0.9f)
                    lineTo(15.78f, 19.67f)
                    quadTo(15.51f, 19.56f, 15.26f, 19.43f)
                    reflectiveQuadTo(14.75f, 19.11f)
                    lineToRelative(-1.48f, 0.46f)
                    lineTo(12.2f, 17.74f)
                    lineToRelative(1.17f, -1.02f)
                    quadTo(13.32f, 16.4f, 13.32f, 16.11f)
                    reflectiveQuadTo(13.37f, 15.5f)
                    lineTo(12.2f, 14.48f)
                    lineToRelative(1.07f, -1.83f)
                    lineToRelative(1.48f, 0.46f)
                    quadToRelative(0.26f, -0.18f, 0.51f, -0.32f)
                    reflectiveQuadToRelative(0.53f, -0.25f)
                    lineToRelative(0.31f, -1.53f)
                    horizontalLineToRelative(2.15f)
                    lineToRelative(0.31f, 1.53f)
                    quadToRelative(0.28f, 0.11f, 0.53f, 0.26f)
                    reflectiveQuadToRelative(0.51f, 0.36f)
                    lineToRelative(1.47f, -0.51f)
                    lineToRelative(1.08f, 1.88f)
                    lineToRelative(-1.18f, 1.02f)
                    quadToRelative(0.06f, 0.28f, 0.05f, 0.59f)
                    reflectiveQuadToRelative(-0.05f, 0.59f)
                    lineToRelative(1.18f, 1.02f)
                    lineToRelative(-1.08f, 1.83f)
                    lineTo(19.59f, 19.11f)
                    quadToRelative(-0.26f, 0.18f, -0.51f, 0.32f)
                    reflectiveQuadToRelative(-0.53f, 0.25f)
                    lineTo(18.24f, 21.2f)
                    horizontalLineTo(16.09f)
                    close()
                    moveToRelative(2.45f, -3.72f)
                    quadToRelative(0.58f, -0.58f, 0.58f, -1.38f)
                    reflectiveQuadTo(18.54f, 14.73f)
                    reflectiveQuadTo(17.17f, 14.16f)
                    reflectiveQuadToRelative(-1.38f, 0.58f)
                    reflectiveQuadToRelative(-0.58f, 1.38f)
                    reflectiveQuadToRelative(0.58f, 1.38f)
                    reflectiveQuadToRelative(1.38f, 0.58f)
                    reflectiveQuadToRelative(1.38f, -0.58f)
                    close()
                    moveTo(11.36f, 9.06f)
                    quadTo(11.93f, 8.49f, 11.93f, 7.7f)
                    reflectiveQuadTo(11.36f, 6.34f)
                    reflectiveQuadTo(10f, 5.77f)
                    reflectiveQuadTo(8.64f, 6.34f)
                    reflectiveQuadTo(8.07f, 7.7f)
                    reflectiveQuadTo(8.64f, 9.06f)
                    reflectiveQuadTo(10f, 9.62f)
                    reflectiveQuadTo(11.36f, 9.06f)
                    close()
                    moveTo(10f, 7.7f)
                    close()
                    moveToRelative(0.29f, 10.33f)
                    close()
                }
            }.build()
            return _manageAccounts!!
        }

    val Timer10Alt1: ImageVector
        get() {
            if (_timer10Alt1 != null) return _timer10Alt1!!
            _timer10Alt1 = ImageVector.Builder(
                name = "timer_10_alt_1",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(8.29f, 17.51f)
                    horizontalLineToRelative(2.1f)
                    verticalLineTo(8.82f)
                    horizontalLineTo(7.35f)
                    verticalLineToRelative(2.1f)
                    horizontalLineTo(8.29f)
                    verticalLineToRelative(6.6f)
                    close()
                    moveToRelative(5.04f, 0f)
                    horizontalLineToRelative(1.51f)
                    quadToRelative(0.82f, 0f, 1.41f, -0.59f)
                    reflectiveQuadToRelative(0.59f, -1.41f)
                    verticalLineTo(10.82f)
                    quadToRelative(0f, -0.82f, -0.59f, -1.41f)
                    reflectiveQuadTo(14.83f, 8.82f)
                    horizontalLineTo(13.32f)
                    quadToRelative(-0.83f, 0f, -1.41f, 0.59f)
                    reflectiveQuadToRelative(-0.59f, 1.41f)
                    verticalLineToRelative(4.69f)
                    quadToRelative(0f, 0.83f, 0.59f, 1.41f)
                    reflectiveQuadToRelative(1.41f, 0.59f)
                    close()
                    moveToRelative(0.1f, -2.1f)
                    verticalLineToRelative(-4.5f)
                    horizontalLineToRelative(1.32f)
                    verticalLineToRelative(4.5f)
                    horizontalLineTo(13.42f)
                    close()
                    moveTo(8.81f, 3f)
                    verticalLineTo(0.81f)
                    horizontalLineToRelative(6.37f)
                    verticalLineTo(3f)
                    horizontalLineTo(8.81f)
                    close()
                    moveTo(8.43f, 21.64f)
                    quadTo(6.76f, 20.91f, 5.5f, 19.66f)
                    reflectiveQuadTo(3.52f, 16.74f)
                    reflectiveQuadTo(2.8f, 13.17f)
                    reflectiveQuadTo(3.52f, 9.6f)
                    reflectiveQuadTo(5.5f, 6.67f)
                    reflectiveQuadTo(8.43f, 4.69f)
                    reflectiveQuadTo(12f, 3.96f)
                    quadToRelative(1.56f, 0f, 3.01f, 0.5f)
                    reflectiveQuadToRelative(2.7f, 1.46f)
                    lineTo(19.19f, 4.45f)
                    lineToRelative(1.54f, 1.54f)
                    lineTo(19.25f, 7.46f)
                    quadToRelative(0.96f, 1.26f, 1.45f, 2.7f)
                    reflectiveQuadToRelative(0.5f, 3.01f)
                    quadToRelative(0f, 1.9f, -0.73f, 3.57f)
                    reflectiveQuadTo(18.5f, 19.66f)
                    reflectiveQuadToRelative(-2.93f, 1.98f)
                    reflectiveQuadTo(12f, 22.36f)
                    reflectiveQuadTo(8.43f, 21.64f)
                    close()
                    moveTo(16.9f, 18.07f)
                    quadToRelative(2.03f, -2.02f, 2.03f, -4.9f)
                    reflectiveQuadTo(16.9f, 8.27f)
                    reflectiveQuadTo(12f, 6.24f)
                    reflectiveQuadTo(7.1f, 8.27f)
                    reflectiveQuadToRelative(-2.03f, 4.9f)
                    reflectiveQuadToRelative(2.03f, 4.9f)
                    reflectiveQuadTo(12f, 20.09f)
                    reflectiveQuadToRelative(4.9f, -2.02f)
                    close()
                    moveTo(12f, 13.17f)
                    close()
                }
            }.build()
            return _timer10Alt1!!
        }

    val SettingsEthernet: ImageVector
        get() {
            if (_settingsEthernet != null) return _settingsEthernet!!
            _settingsEthernet = ImageVector.Builder(
                name = "settings_ethernet",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(17f, 18.19f)
                    lineTo(15.4f, 16.6f)
                    lineTo(19.96f, 12f)
                    lineTo(15.4f, 7.4f)
                    lineTo(17f, 5.81f)
                    lineTo(23.19f, 12f)
                    lineTo(17f, 18.19f)
                    close()
                    moveToRelative(-9.99f, 0f)
                    lineTo(0.81f, 12f)
                    lineTo(7.01f, 5.81f)
                    lineTo(8.61f, 7.4f)
                    lineTo(4.05f, 12f)
                    lineToRelative(4.56f, 4.6f)
                    lineToRelative(-1.6f, 1.59f)
                    close()
                    moveTo(7.32f, 12.75f)
                    quadTo(7.02f, 12.44f, 7.02f, 12f)
                    reflectiveQuadToRelative(0.3f, -0.75f)
                    reflectiveQuadToRelative(0.75f, -0.3f)
                    reflectiveQuadToRelative(0.74f, 0.3f)
                    reflectiveQuadTo(9.11f, 12f)
                    reflectiveQuadToRelative(-0.3f, 0.75f)
                    reflectiveQuadToRelative(-0.74f, 0.3f)
                    reflectiveQuadTo(7.32f, 12.75f)
                    close()
                    moveToRelative(3.93f, 0f)
                    quadTo(10.95f, 12.44f, 10.95f, 12f)
                    reflectiveQuadToRelative(0.3f, -0.75f)
                    reflectiveQuadTo(12f, 10.95f)
                    reflectiveQuadToRelative(0.75f, 0.3f)
                    reflectiveQuadTo(13.05f, 12f)
                    reflectiveQuadToRelative(-0.3f, 0.75f)
                    reflectiveQuadTo(12f, 13.05f)
                    reflectiveQuadToRelative(-0.75f, -0.3f)
                    close()
                    moveToRelative(3.94f, 0f)
                    quadTo(14.89f, 12.44f, 14.89f, 12f)
                    reflectiveQuadToRelative(0.3f, -0.75f)
                    reflectiveQuadToRelative(0.74f, -0.3f)
                    reflectiveQuadToRelative(0.75f, 0.3f)
                    reflectiveQuadTo(16.98f, 12f)
                    reflectiveQuadToRelative(-0.3f, 0.75f)
                    reflectiveQuadToRelative(-0.75f, 0.3f)
                    reflectiveQuadToRelative(-0.74f, -0.3f)
                    close()
                }
            }.build()
            return _settingsEthernet!!
        }

    val EnergyProgramTimeUsed: ImageVector
        get() {
            if (_energyProgramTimeUsed != null) return _energyProgramTimeUsed!!
            _energyProgramTimeUsed = ImageVector.Builder(
                name = "energy_program_time_used",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(10f, 13f)
                    close()
                    moveTo(3.07f, 22.2f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(0.8f, 19.93f)
                    verticalLineTo(6.07f)
                    quadTo(0.8f, 5.13f, 1.46f, 4.46f)
                    reflectiveQuadTo(3.07f, 3.8f)
                    horizontalLineToRelative(8.1f)
                    verticalLineTo(6.07f)
                    horizontalLineTo(3.07f)
                    verticalLineTo(19.93f)
                    horizontalLineTo(16.93f)
                    verticalLineToRelative(-6.1f)
                    horizontalLineTo(19.2f)
                    verticalLineToRelative(6.1f)
                    quadToRelative(0f, 0.94f, -0.67f, 1.61f)
                    reflectiveQuadTo(16.93f, 22.2f)
                    horizontalLineTo(3.07f)
                    close()
                    moveTo(5.04f, 18f)
                    horizontalLineToRelative(2f)
                    verticalLineTo(11f)
                    horizontalLineToRelative(-2f)
                    verticalLineToRelative(7f)
                    close()
                    moveTo(9f, 18f)
                    horizontalLineToRelative(2f)
                    verticalLineTo(8f)
                    horizontalLineTo(9f)
                    verticalLineTo(18f)
                    close()
                    moveToRelative(3.96f, 0f)
                    horizontalLineToRelative(2f)
                    verticalLineTo(14f)
                    horizontalLineToRelative(-2f)
                    verticalLineToRelative(4f)
                    close()
                    moveToRelative(5.22f, -6.17f)
                    quadToRelative(-0.75f, 0f, -1.47f, -0.22f)
                    reflectiveQuadTo(15.36f, 10.96f)
                    lineTo(15f, 11.31f)
                    quadToRelative(-0.3f, 0.29f, -0.72f, 0.29f)
                    reflectiveQuadTo(13.57f, 11.31f)
                    reflectiveQuadTo(13.28f, 10.59f)
                    reflectiveQuadTo(13.57f, 9.88f)
                    lineTo(13.96f, 9.49f)
                    quadToRelative(-0.4f, -0.6f, -0.6f, -1.28f)
                    reflectiveQuadToRelative(-0.2f, -1.4f)
                    quadToRelative(0f, -2.09f, 1.47f, -3.55f)
                    reflectiveQuadTo(18.19f, 1.8f)
                    horizontalLineTo(23.2f)
                    verticalLineTo(6.81f)
                    quadToRelative(0f, 2.09f, -1.47f, 3.55f)
                    reflectiveQuadToRelative(-3.55f, 1.47f)
                    close()
                    moveToRelative(0f, -2.04f)
                    quadToRelative(1.24f, 0f, 2.11f, -0.87f)
                    reflectiveQuadTo(21.17f, 6.81f)
                    verticalLineTo(3.83f)
                    horizontalLineTo(18.19f)
                    quadToRelative(-1.24f, 0f, -2.11f, 0.87f)
                    reflectiveQuadTo(15.2f, 6.81f)
                    quadToRelative(0f, 0.31f, 0.06f, 0.61f)
                    reflectiveQuadToRelative(0.18f, 0.59f)
                    lineTo(18.02f, 5.43f)
                    quadTo(18.3f, 5.14f, 18.73f, 5.14f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    quadToRelative(0.31f, 0.31f, 0.31f, 0.73f)
                    reflectiveQuadTo(19.45f, 6.88f)
                    lineTo(16.87f, 9.46f)
                    quadToRelative(0.31f, 0.15f, 0.64f, 0.24f)
                    reflectiveQuadTo(18.19f, 9.8f)
                    close()
                    moveTo(18.05f, 6.83f)
                    close()
                }
            }.build()
            return _energyProgramTimeUsed!!
        }

    val Deskphone: ImageVector
        get() {
            if (_deskphone != null) return _deskphone!!
            _deskphone = ImageVector.Builder(
                name = "deskphone",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(17.17f, 18.94f)
                    horizontalLineToRelative(1.88f)
                    verticalLineTo(4.95f)
                    horizontalLineTo(17.17f)
                    verticalLineTo(18.94f)
                    close()
                    moveTo(7.66f, 13.71f)
                    quadTo(7.95f, 13.43f, 7.95f, 13f)
                    reflectiveQuadTo(7.66f, 12.29f)
                    reflectiveQuadTo(6.95f, 12f)
                    reflectiveQuadTo(6.24f, 12.29f)
                    reflectiveQuadTo(5.95f, 13f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadTo(6.95f, 14f)
                    reflectiveQuadTo(7.66f, 13.71f)
                    close()
                    moveToRelative(0f, 3f)
                    quadTo(7.95f, 16.43f, 7.95f, 16f)
                    reflectiveQuadTo(7.66f, 15.29f)
                    reflectiveQuadTo(6.95f, 15f)
                    reflectiveQuadTo(6.24f, 15.29f)
                    reflectiveQuadTo(5.95f, 16f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadTo(6.95f, 17f)
                    reflectiveQuadTo(7.66f, 16.71f)
                    close()
                    moveTo(5.95f, 11f)
                    horizontalLineToRelative(8f)
                    verticalLineTo(7f)
                    horizontalLineToRelative(-8f)
                    verticalLineToRelative(4f)
                    close()
                    moveToRelative(4.71f, 2.71f)
                    quadTo(10.95f, 13.43f, 10.95f, 13f)
                    reflectiveQuadTo(10.66f, 12.29f)
                    reflectiveQuadTo(9.95f, 12f)
                    reflectiveQuadTo(9.24f, 12.29f)
                    reflectiveQuadTo(8.95f, 13f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadTo(9.95f, 14f)
                    reflectiveQuadToRelative(0.71f, -0.29f)
                    close()
                    moveToRelative(0f, 3f)
                    quadTo(10.95f, 16.43f, 10.95f, 16f)
                    reflectiveQuadTo(10.66f, 15.29f)
                    reflectiveQuadTo(9.95f, 15f)
                    reflectiveQuadTo(9.24f, 15.29f)
                    reflectiveQuadTo(8.95f, 16f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadTo(9.95f, 17f)
                    reflectiveQuadToRelative(0.71f, -0.29f)
                    close()
                    moveToRelative(3f, -3f)
                    quadTo(13.95f, 13.43f, 13.95f, 13f)
                    reflectiveQuadTo(13.66f, 12.29f)
                    reflectiveQuadTo(12.95f, 12f)
                    reflectiveQuadToRelative(-0.71f, 0.29f)
                    reflectiveQuadTo(11.95f, 13f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadTo(12.95f, 14f)
                    reflectiveQuadToRelative(0.71f, -0.29f)
                    close()
                    moveToRelative(0f, 3f)
                    quadTo(13.95f, 16.43f, 13.95f, 16f)
                    reflectiveQuadTo(13.66f, 15.29f)
                    reflectiveQuadTo(12.95f, 15f)
                    reflectiveQuadToRelative(-0.71f, 0.29f)
                    reflectiveQuadTo(11.95f, 16f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadTo(12.95f, 17f)
                    reflectiveQuadToRelative(0.71f, -0.29f)
                    close()
                    moveTo(14.95f, 18f)
                    verticalLineTo(6f)
                    horizontalLineToRelative(-10f)
                    verticalLineTo(18f)
                    horizontalLineToRelative(10f)
                    close()
                    moveToRelative(2.28f, 3.16f)
                    quadToRelative(-0.58f, 0f, -1.03f, -0.26f)
                    reflectiveQuadTo(15.42f, 20.22f)
                    horizontalLineTo(5.01f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(2.74f, 17.94f)
                    verticalLineTo(6.06f)
                    quadTo(2.74f, 5.12f, 3.4f, 4.45f)
                    reflectiveQuadTo(5.01f, 3.78f)
                    horizontalLineTo(15.32f)
                    quadToRelative(0.31f, -0.47f, 0.8f, -0.76f)
                    reflectiveQuadTo(17.23f, 2.74f)
                    horizontalLineToRelative(1.76f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadToRelative(0.67f, 1.61f)
                    verticalLineTo(18.88f)
                    quadToRelative(0f, 0.94f, -0.67f, 1.61f)
                    reflectiveQuadToRelative(-1.61f, 0.67f)
                    horizontalLineTo(17.23f)
                    close()
                    moveTo(4.95f, 18f)
                    verticalLineTo(6f)
                    verticalLineTo(18f)
                    close()
                }
            }.build()
            return _deskphone!!
        }

    val Hub: ImageVector
        get() {
            if (_hub != null) return _hub!!
            _hub = ImageVector.Builder(
                name = "hub",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(3.7f, 22.35f)
                    quadTo(2.77f, 21.42f, 2.77f, 20.09f)
                    reflectiveQuadTo(3.7f, 17.84f)
                    reflectiveQuadTo(5.95f, 16.91f)
                    quadToRelative(0.35f, 0f, 0.67f, 0.07f)
                    reflectiveQuadToRelative(0.59f, 0.19f)
                    lineTo(8.52f, 15.51f)
                    quadTo(7.85f, 14.75f, 7.57f, 13.78f)
                    reflectiveQuadTo(7.44f, 11.86f)
                    lineTo(5.55f, 11.19f)
                    quadTo(5.11f, 11.82f, 4.43f, 12.21f)
                    reflectiveQuadTo(2.91f, 12.59f)
                    quadToRelative(-1.33f, 0f, -2.26f, -0.93f)
                    reflectiveQuadTo(-0.28f, 9.41f)
                    quadToRelative(0f, -1.33f, 0.93f, -2.26f)
                    reflectiveQuadTo(2.91f, 6.22f)
                    reflectiveQuadTo(5.16f, 7.15f)
                    reflectiveQuadTo(6.09f, 9.41f)
                    quadToRelative(0f, 0.05f, 0f, 0.09f)
                    reflectiveQuadToRelative(0f, 0.09f)
                    lineToRelative(1.88f, 0.69f)
                    quadTo(8.47f, 9.4f, 9.3f, 8.78f)
                    reflectiveQuadToRelative(1.86f, -0.8f)
                    verticalLineTo(5.93f)
                    quadTo(10.19f, 5.65f, 9.5f, 4.82f)
                    reflectiveQuadTo(8.81f, 2.86f)
                    quadToRelative(0f, -1.33f, 0.93f, -2.26f)
                    reflectiveQuadTo(12f, -0.32f)
                    reflectiveQuadToRelative(2.26f, 0.93f)
                    reflectiveQuadToRelative(0.93f, 2.26f)
                    quadToRelative(0f, 1.13f, -0.69f, 1.96f)
                    reflectiveQuadTo(12.84f, 5.93f)
                    verticalLineTo(7.98f)
                    quadToRelative(1.03f, 0.19f, 1.86f, 0.81f)
                    reflectiveQuadToRelative(1.33f, 1.5f)
                    lineToRelative(1.88f, -0.7f)
                    quadToRelative(0f, -0.05f, 0f, -0.09f)
                    reflectiveQuadToRelative(0f, -0.09f)
                    quadToRelative(0f, -1.33f, 0.93f, -2.26f)
                    reflectiveQuadTo(21.09f, 6.22f)
                    quadToRelative(1.33f, 0f, 2.26f, 0.93f)
                    reflectiveQuadToRelative(0.93f, 2.26f)
                    reflectiveQuadToRelative(-0.93f, 2.25f)
                    reflectiveQuadToRelative(-2.26f, 0.93f)
                    quadToRelative(-0.84f, 0f, -1.53f, -0.39f)
                    reflectiveQuadTo(18.45f, 11.18f)
                    lineToRelative(-1.89f, 0.67f)
                    quadToRelative(0.13f, 0.96f, -0.13f, 1.91f)
                    reflectiveQuadToRelative(-0.95f, 1.74f)
                    lineToRelative(1.32f, 1.65f)
                    quadToRelative(0.27f, -0.13f, 0.58f, -0.19f)
                    reflectiveQuadToRelative(0.66f, -0.06f)
                    quadToRelative(1.32f, 0f, 2.25f, 0.93f)
                    reflectiveQuadToRelative(0.93f, 2.25f)
                    reflectiveQuadTo(20.3f, 22.35f)
                    reflectiveQuadToRelative(-2.25f, 0.93f)
                    reflectiveQuadTo(15.79f, 22.35f)
                    reflectiveQuadTo(14.86f, 20.09f)
                    quadToRelative(0f, -0.53f, 0.17f, -1.01f)
                    reflectiveQuadToRelative(0.44f, -0.87f)
                    lineTo(14.16f, 16.55f)
                    quadToRelative(-1.01f, 0.56f, -2.18f, 0.56f)
                    reflectiveQuadTo(9.81f, 16.55f)
                    lineTo(8.53f, 18.21f)
                    quadToRelative(0.27f, 0.38f, 0.44f, 0.87f)
                    reflectiveQuadToRelative(0.17f, 1.01f)
                    quadToRelative(0f, 1.33f, -0.93f, 2.26f)
                    reflectiveQuadTo(5.95f, 23.28f)
                    reflectiveQuadTo(3.7f, 22.35f)
                    close()
                    moveTo(2.91f, 10.41f)
                    quadToRelative(0.43f, 0f, 0.71f, -0.29f)
                    reflectiveQuadTo(3.91f, 9.41f)
                    reflectiveQuadTo(3.62f, 8.7f)
                    reflectiveQuadTo(2.91f, 8.41f)
                    reflectiveQuadTo(2.2f, 8.7f)
                    reflectiveQuadTo(1.91f, 9.41f)
                    reflectiveQuadTo(2.2f, 10.12f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    close()
                    moveTo(6.66f, 20.8f)
                    quadTo(6.95f, 20.51f, 6.95f, 20.09f)
                    reflectiveQuadTo(6.66f, 19.38f)
                    reflectiveQuadTo(5.95f, 19.09f)
                    reflectiveQuadTo(5.24f, 19.38f)
                    reflectiveQuadTo(4.95f, 20.09f)
                    reflectiveQuadTo(5.24f, 20.8f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    reflectiveQuadTo(6.66f, 20.8f)
                    close()
                    moveTo(12.71f, 3.57f)
                    quadTo(13f, 3.29f, 13f, 2.86f)
                    reflectiveQuadTo(12.71f, 2.15f)
                    reflectiveQuadTo(12f, 1.86f)
                    reflectiveQuadTo(11.29f, 2.15f)
                    reflectiveQuadTo(11f, 2.86f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadTo(12f, 3.86f)
                    reflectiveQuadTo(12.71f, 3.57f)
                    close()
                    moveTo(12f, 14.83f)
                    quadToRelative(0.98f, 0f, 1.66f, -0.68f)
                    reflectiveQuadTo(14.33f, 12.5f)
                    reflectiveQuadTo(13.66f, 10.84f)
                    reflectiveQuadTo(12f, 10.17f)
                    reflectiveQuadToRelative(-1.66f, 0.68f)
                    reflectiveQuadTo(9.67f, 12.5f)
                    reflectiveQuadToRelative(0.68f, 1.66f)
                    reflectiveQuadTo(12f, 14.83f)
                    close()
                    moveToRelative(6.76f, 5.97f)
                    quadToRelative(0.29f, -0.29f, 0.29f, -0.71f)
                    reflectiveQuadTo(18.76f, 19.38f)
                    reflectiveQuadTo(18.05f, 19.09f)
                    reflectiveQuadToRelative(-0.71f, 0.29f)
                    reflectiveQuadToRelative(-0.29f, 0.71f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    reflectiveQuadTo(18.76f, 20.8f)
                    close()
                    moveTo(21.8f, 10.12f)
                    quadTo(22.09f, 9.84f, 22.09f, 9.41f)
                    reflectiveQuadTo(21.8f, 8.7f)
                    reflectiveQuadTo(21.09f, 8.41f)
                    reflectiveQuadTo(20.38f, 8.7f)
                    reflectiveQuadTo(20.09f, 9.41f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    reflectiveQuadTo(21.8f, 10.12f)
                    close()
                    moveTo(12f, 2.86f)
                    close()
                    moveTo(2.91f, 9.41f)
                    close()
                    moveTo(12f, 12.5f)
                    close()
                    moveTo(21.09f, 9.41f)
                    close()
                    moveTo(5.95f, 20.09f)
                    close()
                    moveToRelative(12.1f, 0f)
                    close()
                }
            }.build()
            return _hub!!
        }

    val Orbit: ImageVector
        get() {
            if (_orbit != null) return _orbit!!
            _orbit = ImageVector.Builder(
                name = "orbit",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(5.83f, 21.82f)
                    quadToRelative(-1.51f, 0f, -2.58f, -1.07f)
                    reflectiveQuadTo(2.18f, 18.17f)
                    reflectiveQuadTo(3.25f, 15.58f)
                    reflectiveQuadTo(5.83f, 14.51f)
                    reflectiveQuadToRelative(2.58f, 1.07f)
                    reflectiveQuadToRelative(1.07f, 2.58f)
                    quadToRelative(0f, 0.53f, -0.14f, 1.02f)
                    reflectiveQuadTo(8.9f, 20.13f)
                    lineTo(8.9f, 19.3f)
                    quadToRelative(0.74f, 0.31f, 1.53f, 0.47f)
                    reflectiveQuadTo(12f, 19.93f)
                    quadToRelative(3.31f, 0f, 5.62f, -2.31f)
                    reflectiveQuadTo(19.93f, 12f)
                    horizontalLineTo(22.2f)
                    quadToRelative(0f, 2.12f, -0.8f, 3.98f)
                    reflectiveQuadToRelative(-2.18f, 3.24f)
                    reflectiveQuadTo(15.98f, 21.4f)
                    reflectiveQuadTo(12f, 22.2f)
                    quadToRelative(-1.12f, 0f, -2.19f, -0.23f)
                    reflectiveQuadTo(7.74f, 21.28f)
                    quadTo(7.31f, 21.55f, 6.82f, 21.69f)
                    reflectiveQuadTo(5.83f, 21.82f)
                    close()
                    moveTo(6.81f, 19.15f)
                    quadToRelative(0.4f, -0.4f, 0.4f, -0.98f)
                    reflectiveQuadTo(6.81f, 17.19f)
                    reflectiveQuadTo(5.83f, 16.78f)
                    reflectiveQuadToRelative(-0.98f, 0.4f)
                    reflectiveQuadToRelative(-0.4f, 0.98f)
                    reflectiveQuadToRelative(0.4f, 0.98f)
                    reflectiveQuadToRelative(0.98f, 0.4f)
                    reflectiveQuadToRelative(0.98f, -0.4f)
                    close()
                    moveTo(12f, 15.66f)
                    quadToRelative(-1.51f, 0f, -2.58f, -1.07f)
                    reflectiveQuadTo(8.34f, 12f)
                    reflectiveQuadTo(9.42f, 9.41f)
                    reflectiveQuadTo(12f, 8.34f)
                    reflectiveQuadToRelative(2.58f, 1.07f)
                    reflectiveQuadTo(15.66f, 12f)
                    reflectiveQuadToRelative(-1.07f, 2.58f)
                    reflectiveQuadTo(12f, 15.66f)
                    close()
                    moveTo(1.8f, 12f)
                    quadTo(1.8f, 9.88f, 2.6f, 8.02f)
                    reflectiveQuadTo(4.78f, 4.78f)
                    reflectiveQuadTo(8.02f, 2.6f)
                    reflectiveQuadTo(12f, 1.8f)
                    quadToRelative(1.12f, 0f, 2.19f, 0.23f)
                    reflectiveQuadToRelative(2.07f, 0.69f)
                    quadTo(16.69f, 2.45f, 17.18f, 2.31f)
                    reflectiveQuadTo(18.17f, 2.18f)
                    quadToRelative(1.52f, 0f, 2.58f, 1.07f)
                    reflectiveQuadToRelative(1.07f, 2.58f)
                    reflectiveQuadTo(20.76f, 8.41f)
                    reflectiveQuadTo(18.17f, 9.48f)
                    reflectiveQuadTo(15.59f, 8.41f)
                    reflectiveQuadTo(14.52f, 5.83f)
                    quadToRelative(0f, -0.53f, 0.14f, -1.02f)
                    reflectiveQuadTo(15.1f, 3.87f)
                    verticalLineTo(4.7f)
                    quadTo(14.36f, 4.39f, 13.58f, 4.23f)
                    reflectiveQuadTo(12f, 4.07f)
                    quadToRelative(-3.31f, 0f, -5.62f, 2.31f)
                    reflectiveQuadTo(4.07f, 12f)
                    horizontalLineTo(1.8f)
                    close()
                    moveTo(18.17f, 7.21f)
                    quadToRelative(0.58f, 0f, 0.98f, -0.4f)
                    reflectiveQuadToRelative(0.4f, -0.98f)
                    reflectiveQuadTo(19.15f, 4.85f)
                    reflectiveQuadTo(18.17f, 4.45f)
                    reflectiveQuadToRelative(-0.98f, 0.4f)
                    reflectiveQuadToRelative(-0.4f, 0.98f)
                    reflectiveQuadToRelative(0.4f, 0.98f)
                    reflectiveQuadToRelative(0.98f, 0.4f)
                    close()
                    moveTo(5.83f, 18.17f)
                    close()
                    moveTo(18.17f, 5.83f)
                    close()
                }
            }.build()
            return _orbit!!
        }

    val BrowseActivity: ImageVector
        get() {
            if (_browseActivity != null) return _browseActivity!!
            _browseActivity = ImageVector.Builder(
                name = "browse_activity",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(1.8f, 9f)
                    verticalLineTo(5.07f)
                    quadTo(1.8f, 4.13f, 2.46f, 3.46f)
                    reflectiveQuadTo(4.07f, 2.8f)
                    horizontalLineTo(19.93f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadTo(22.2f, 5.07f)
                    verticalLineTo(9f)
                    horizontalLineTo(19.93f)
                    verticalLineTo(5.07f)
                    horizontalLineTo(4.07f)
                    verticalLineTo(9f)
                    horizontalLineTo(1.8f)
                    close()
                    moveToRelative(2.28f, 9.2f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(1.8f, 15.93f)
                    verticalLineTo(11f)
                    horizontalLineTo(4.07f)
                    verticalLineToRelative(4.93f)
                    horizontalLineTo(19.93f)
                    verticalLineTo(11f)
                    horizontalLineTo(22.2f)
                    verticalLineToRelative(4.93f)
                    quadToRelative(0f, 0.94f, -0.67f, 1.61f)
                    reflectiveQuadTo(19.93f, 18.2f)
                    horizontalLineTo(4.07f)
                    close()
                    moveTo(0.81f, 21.29f)
                    verticalLineTo(19.2f)
                    horizontalLineTo(23.19f)
                    verticalLineToRelative(2.09f)
                    horizontalLineTo(0.81f)
                    close()
                    moveTo(12f, 10.5f)
                    close()
                    moveTo(1.8f, 11f)
                    verticalLineTo(9f)
                    horizontalLineTo(8f)
                    quadTo(8.28f, 9f, 8.53f, 9.15f)
                    reflectiveQuadTo(8.9f, 9.55f)
                    lineToRelative(1.18f, 2.33f)
                    lineTo(13.14f, 6.51f)
                    quadTo(13.26f, 6.28f, 13.49f, 6.15f)
                    reflectiveQuadTo(14f, 6.01f)
                    quadToRelative(0.28f, 0f, 0.53f, 0.13f)
                    reflectiveQuadToRelative(0.38f, 0.4f)
                    lineTo(16.13f, 9f)
                    horizontalLineTo(22.2f)
                    verticalLineToRelative(2f)
                    horizontalLineTo(15.58f)
                    quadToRelative(-0.32f, 0f, -0.6f, -0.16f)
                    reflectiveQuadTo(14.56f, 10.37f)
                    lineTo(13.95f, 9.13f)
                    lineToRelative(-3.07f, 5.36f)
                    quadToRelative(-0.13f, 0.26f, -0.38f, 0.38f)
                    reflectiveQuadTo(9.98f, 15f)
                    reflectiveQuadTo(9.47f, 14.85f)
                    reflectiveQuadTo(9.1f, 14.45f)
                    lineTo(7.38f, 11f)
                    horizontalLineTo(1.8f)
                    close()
                }
            }.build()
            return _browseActivity!!
        }

    val Overview: ImageVector
        get() {
            if (_overview != null) return _overview!!
            _overview = ImageVector.Builder(
                name = "overview",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    fillAlpha = 1f,
                    stroke = null,
                    strokeAlpha = 1f,
                    strokeLineWidth = 1f,
                    strokeLineCap = StrokeCap.Butt,
                    strokeLineJoin = StrokeJoin.Bevel,
                    strokeLineMiter = 1f,
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(19.6f, 20.51f)
                    lineToRelative(0.7f, -0.7f)
                    lineTo(18.43f, 17.93f)
                    verticalLineToRelative(-2.8f)
                    horizontalLineToRelative(-1f)
                    verticalLineToRelative(3.2f)
                    lineToRelative(2.18f, 2.18f)
                    close()
                    moveTo(5.07f, 21.22f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(2.8f, 18.95f)
                    verticalLineTo(5.09f)
                    quadTo(2.8f, 4.15f, 3.47f, 3.48f)
                    reflectiveQuadTo(5.07f, 2.81f)
                    horizontalLineTo(18.93f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadTo(21.2f, 5.09f)
                    verticalLineToRelative(6.9f)
                    quadTo(20.67f, 11.7f, 20.11f, 11.5f)
                    reflectiveQuadTo(18.93f, 11.21f)
                    verticalLineTo(5.09f)
                    horizontalLineTo(5.07f)
                    verticalLineTo(18.95f)
                    horizontalLineToRelative(5.89f)
                    quadToRelative(0.06f, 0.63f, 0.24f, 1.2f)
                    reflectiveQuadToRelative(0.44f, 1.08f)
                    horizontalLineTo(5.07f)
                    close()
                    moveToRelative(0f, -3.08f)
                    quadToRelative(0f, 0.22f, 0f, 0.41f)
                    reflectiveQuadToRelative(0f, 0.39f)
                    verticalLineTo(5.09f)
                    verticalLineToRelative(6.12f)
                    quadToRelative(0f, -0.05f, 0f, -0.06f)
                    reflectiveQuadToRelative(0f, -0.01f)
                    reflectiveQuadToRelative(0f, 2.05f)
                    reflectiveQuadToRelative(0f, 4.95f)
                    close()
                    moveToRelative(2f, -1.19f)
                    horizontalLineToRelative(3.97f)
                    quadToRelative(0.09f, -0.53f, 0.26f, -1.03f)
                    reflectiveQuadToRelative(0.4f, -0.98f)
                    horizontalLineTo(7.07f)
                    verticalLineToRelative(2f)
                    close()
                    moveToRelative(0f, -3.93f)
                    horizontalLineToRelative(6.09f)
                    quadToRelative(0.78f, -0.71f, 1.73f, -1.18f)
                    reflectiveQuadToRelative(2.04f, -0.64f)
                    verticalLineTo(11.02f)
                    horizontalLineTo(7.07f)
                    verticalLineToRelative(2f)
                    close()
                    moveToRelative(0f, -3.93f)
                    horizontalLineToRelative(9.86f)
                    verticalLineToRelative(-2f)
                    horizontalLineTo(7.07f)
                    verticalLineToRelative(2f)
                    close()
                    moveTo(17.93f, 23.13f)
                    quadToRelative(-2.08f, 0f, -3.54f, -1.46f)
                    reflectiveQuadTo(12.93f, 18.13f)
                    reflectiveQuadToRelative(1.46f, -3.54f)
                    reflectiveQuadToRelative(3.54f, -1.46f)
                    reflectiveQuadToRelative(3.54f, 1.46f)
                    reflectiveQuadToRelative(1.46f, 3.54f)
                    reflectiveQuadToRelative(-1.46f, 3.54f)
                    reflectiveQuadToRelative(-3.54f, 1.46f)
                    close()
                }
            }.build()
            return _overview!!
        }
}

private var _swapDrivingAppsWheel: ImageVector? = null
private var _subscriptions: ImageVector? = null
private var _precisionManufacturing: ImageVector? = null
private var _box: ImageVector? = null
private var _handMeal: ImageVector? = null
private var _ruleFolder: ImageVector? = null
private var _localFireDepartment: ImageVector? = null
private var _globeAsia: ImageVector? = null
private var _graph2: ImageVector? = null
private var _cellTower: ImageVector? = null
private var _smartToy: ImageVector? = null
private var _dns: ImageVector? = null
private var _route: ImageVector? = null
private var _security: ImageVector? = null
private var _contentPasteSearch: ImageVector? = null
private var _personPlay: ImageVector? = null
private var _addTask: ImageVector? = null
private var _hardDisk: ImageVector? = null
private var _backup: ImageVector? = null
private var _power: ImageVector? = null
private var _manageAccounts: ImageVector? = null
private var _timer10Alt1: ImageVector? = null
private var _settingsEthernet: ImageVector? = null
private var _energyProgramTimeUsed: ImageVector? = null
private var _deskphone: ImageVector? = null
private var _hub: ImageVector? = null
private var _orbit: ImageVector? = null
private var _browseActivity: ImageVector? = null
private var _overview: ImageVector? = null
