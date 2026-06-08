package com.hg.openwrtmanager.compose

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathFillType
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.graphics.vector.path
import androidx.compose.ui.unit.dp

object TrafficMaterialSymbols {
    val Travel: ImageVector
        get() {
            if (_travel != null) return _travel!!
            _travel = ImageVector.Builder(
                name = "travel",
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
                    moveTo(9.94f, 21.34f)
                    lineTo(7.38f, 16.59f)
                    lineTo(2.63f, 14.03f)
                    lineTo(4.59f, 12.1f)
                    lineToRelative(3.64f, 0.64f)
                    lineToRelative(2.38f, -2.38f)
                    lineTo(2.63f, 6.95f)
                    lineTo(4.93f, 4.61f)
                    lineToRelative(9.68f, 1.72f)
                    lineTo(17.69f, 3.26f)
                    quadTo(18.3f, 2.65f, 19.21f, 2.65f)
                    reflectiveQuadToRelative(1.52f, 0.62f)
                    reflectiveQuadToRelative(0.62f, 1.51f)
                    reflectiveQuadTo(20.74f, 6.29f)
                    lineTo(17.65f, 9.38f)
                    lineToRelative(1.72f, 9.67f)
                    lineToRelative(-2.32f, 2.32f)
                    lineTo(13.62f, 13.39f)
                    lineToRelative(-2.38f, 2.38f)
                    lineToRelative(0.66f, 3.62f)
                    lineTo(9.94f, 21.34f)
                    close()
                }
            }.build()
            return _travel!!
        }

    val Commit: ImageVector
        get() {
            if (_commit != null) return _commit!!
            _commit = ImageVector.Builder(
                name = "commit",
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
                    moveTo(8.77f, 16f)
                    quadTo(7.38f, 14.86f, 6.99f, 13.14f)
                    horizontalLineTo(1.8f)
                    verticalLineTo(10.86f)
                    horizontalLineToRelative(5.2f)
                    quadTo(7.38f, 9.14f, 8.77f, 8f)
                    reflectiveQuadTo(12f, 6.86f)
                    reflectiveQuadTo(15.23f, 8f)
                    reflectiveQuadToRelative(1.78f, 2.86f)
                    horizontalLineToRelative(5.2f)
                    verticalLineToRelative(2.28f)
                    horizontalLineToRelative(-5.2f)
                    quadTo(16.62f, 14.86f, 15.23f, 16f)
                    reflectiveQuadTo(12f, 17.14f)
                    reflectiveQuadTo(8.77f, 16f)
                    close()
                    moveTo(12f, 14.86f)
                    quadToRelative(1.19f, 0f, 2.03f, -0.84f)
                    reflectiveQuadTo(14.86f, 12f)
                    reflectiveQuadTo(14.03f, 9.97f)
                    reflectiveQuadTo(12f, 9.14f)
                    reflectiveQuadTo(9.97f, 9.97f)
                    reflectiveQuadTo(9.14f, 12f)
                    reflectiveQuadToRelative(0.84f, 2.03f)
                    reflectiveQuadTo(12f, 14.86f)
                    close()
                }
            }.build()
            return _commit!!
        }

    val ModeFan2: ImageVector
        get() {
            if (_modeFan2 != null) return _modeFan2!!
            _modeFan2 = ImageVector.Builder(
                name = "mode_fan_2",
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
                    moveTo(18.73f, 16.9f)
                    quadToRelative(0f, 1.38f, -0.69f, 2.54f)
                    reflectiveQuadToRelative(-1.87f, 1.85f)
                    lineToRelative(-0.92f, 0.54f)
                    quadToRelative(-0.35f, 0.2f, -0.72f, 0.3f)
                    reflectiveQuadToRelative(-0.78f, 0.1f)
                    quadToRelative(-0.59f, 0f, -1.11f, -0.2f)
                    reflectiveQuadTo(11.69f, 21.41f)
                    quadTo(10.96f, 20.72f, 10.81f, 19.72f)
                    reflectiveQuadToRelative(0.29f, -1.91f)
                    lineToRelative(0.38f, -0.79f)
                    quadToRelative(0.09f, -0.18f, 0.18f, -0.35f)
                    reflectiveQuadToRelative(0.13f, -0.37f)
                    quadToRelative(0.04f, -0.08f, -0.01f, -0.16f)
                    reflectiveQuadTo(11.66f, 16.03f)
                    reflectiveQuadTo(11.51f, 16.02f)
                    reflectiveQuadToRelative(-0.13f, 0.11f)
                    quadToRelative(-0.28f, 0.58f, -0.7f, 1.07f)
                    reflectiveQuadTo(9.7f, 17.99f)
                    quadTo(9.11f, 18.34f, 8.45f, 18.52f)
                    reflectiveQuadTo(7.1f, 18.71f)
                    quadToRelative(-1.37f, 0f, -2.55f, -0.66f)
                    reflectiveQuadTo(2.72f, 16.18f)
                    lineTo(2.18f, 15.26f)
                    quadTo(1.97f, 14.93f, 1.87f, 14.55f)
                    reflectiveQuadTo(1.77f, 13.78f)
                    quadToRelative(0f, -0.58f, 0.21f, -1.1f)
                    reflectiveQuadToRelative(0.6f, -0.94f)
                    quadTo(3.27f, 11f, 4.28f, 10.84f)
                    reflectiveQuadToRelative(1.9f, 0.29f)
                    lineToRelative(0.8f, 0.38f)
                    quadToRelative(0.18f, 0.1f, 0.34f, 0.18f)
                    reflectiveQuadToRelative(0.37f, 0.13f)
                    quadToRelative(0.1f, 0.03f, 0.17f, -0.02f)
                    reflectiveQuadTo(7.97f, 11.67f)
                    reflectiveQuadTo(7.98f, 11.51f)
                    reflectiveQuadTo(7.87f, 11.39f)
                    quadTo(6.61f, 10.85f, 5.94f, 9.68f)
                    reflectiveQuadTo(5.26f, 7.13f)
                    reflectiveQuadTo(5.95f, 4.57f)
                    reflectiveQuadTo(7.82f, 2.71f)
                    lineTo(8.73f, 2.21f)
                    quadTo(9.09f, 2f, 9.48f, 1.9f)
                    reflectiveQuadTo(10.27f, 1.8f)
                    quadToRelative(0.58f, 0f, 1.1f, 0.21f)
                    reflectiveQuadToRelative(0.94f, 0.61f)
                    quadToRelative(0.71f, 0.71f, 0.86f, 1.71f)
                    reflectiveQuadTo(12.86f, 6.21f)
                    lineTo(12.48f, 7f)
                    quadTo(12.4f, 7.18f, 12.31f, 7.35f)
                    reflectiveQuadTo(12.18f, 7.72f)
                    quadTo(12.14f, 7.79f, 12.2f, 7.86f)
                    reflectiveQuadToRelative(0.13f, 0.12f)
                    quadToRelative(0.08f, 0.03f, 0.16f, 0f)
                    reflectiveQuadTo(12.61f, 7.87f)
                    quadTo(13.2f, 6.65f, 14.36f, 5.97f)
                    reflectiveQuadTo(16.87f, 5.29f)
                    quadToRelative(1.37f, 0f, 2.56f, 0.66f)
                    reflectiveQuadToRelative(1.85f, 1.86f)
                    lineToRelative(0.51f, 0.92f)
                    quadToRelative(0.2f, 0.35f, 0.29f, 0.72f)
                    reflectiveQuadToRelative(0.09f, 0.75f)
                    quadToRelative(0f, 0.59f, -0.2f, 1.11f)
                    reflectiveQuadToRelative(-0.61f, 0.96f)
                    quadToRelative(-0.67f, 0.73f, -1.67f, 0.89f)
                    reflectiveQuadToRelative(-1.9f, -0.3f)
                    lineTo(16.99f, 12.48f)
                    quadTo(16.81f, 12.41f, 16.65f, 12.33f)
                    reflectiveQuadTo(16.28f, 12.2f)
                    quadTo(16.2f, 12.16f, 16.14f, 12.21f)
                    reflectiveQuadToRelative(-0.12f, 0.13f)
                    quadToRelative(-0.03f, 0.08f, 0f, 0.16f)
                    reflectiveQuadToRelative(0.1f, 0.13f)
                    quadToRelative(1.25f, 0.56f, 1.93f, 1.73f)
                    reflectiveQuadToRelative(0.67f, 2.55f)
                    close()
                    moveToRelative(-4.57f, 3.01f)
                    lineToRelative(0.91f, -0.53f)
                    quadToRelative(0.68f, -0.39f, 1.06f, -1.04f)
                    reflectiveQuadTo(16.53f, 16.9f)
                    quadToRelative(0f, -0.74f, -0.36f, -1.38f)
                    reflectiveQuadTo(15.16f, 14.54f)
                    quadTo(14.29f, 14.08f, 13.98f, 13.15f)
                    reflectiveQuadToRelative(0.1f, -1.83f)
                    quadToRelative(0.42f, -0.95f, 1.45f, -1.21f)
                    reflectiveQuadToRelative(2.02f, 0.22f)
                    lineToRelative(1.19f, 0.59f)
                    quadTo(19.01f, 11.04f, 19.3f, 11f)
                    reflectiveQuadToRelative(0.48f, -0.23f)
                    quadToRelative(0.2f, -0.19f, 0.24f, -0.45f)
                    reflectiveQuadTo(19.91f, 9.84f)
                    lineTo(19.38f, 8.92f)
                    quadTo(18.97f, 8.22f, 18.29f, 7.82f)
                    reflectiveQuadTo(16.8f, 7.42f)
                    quadToRelative(-0.72f, 0f, -1.34f, 0.38f)
                    reflectiveQuadTo(14.52f, 8.83f)
                    quadTo(14.09f, 9.7f, 13.16f, 10f)
                    reflectiveQuadTo(11.33f, 9.9f)
                    quadTo(10.41f, 9.48f, 10.1f, 8.52f)
                    reflectiveQuadTo(10.24f, 6.64f)
                    lineToRelative(0.69f, -1.4f)
                    quadTo(11.05f, 5.01f, 11.01f, 4.72f)
                    reflectiveQuadTo(10.77f, 4.25f)
                    reflectiveQuadTo(10.31f, 4f)
                    reflectiveQuadTo(9.8f, 4.09f)
                    lineTo(8.89f, 4.63f)
                    quadTo(8.22f, 5.01f, 7.83f, 5.69f)
                    reflectiveQuadTo(7.43f, 7.14f)
                    quadToRelative(0f, 0.73f, 0.36f, 1.36f)
                    reflectiveQuadTo(8.81f, 9.48f)
                    quadToRelative(0.82f, 0.45f, 1.16f, 1.3f)
                    reflectiveQuadToRelative(0f, 1.71f)
                    quadToRelative(-0.41f, 1f, -1.44f, 1.35f)
                    reflectiveQuadTo(6.51f, 13.71f)
                    lineTo(5.24f, 13.07f)
                    quadTo(4.98f, 12.94f, 4.7f, 12.98f)
                    reflectiveQuadTo(4.21f, 13.24f)
                    quadToRelative(-0.19f, 0.2f, -0.23f, 0.45f)
                    reflectiveQuadToRelative(0.1f, 0.49f)
                    lineTo(4.62f, 15.1f)
                    quadToRelative(0.39f, 0.68f, 1.05f, 1.05f)
                    reflectiveQuadToRelative(1.44f, 0.37f)
                    quadToRelative(0.39f, 0f, 0.75f, -0.1f)
                    reflectiveQuadTo(8.57f, 16.14f)
                    quadToRelative(0.29f, -0.16f, 0.5f, -0.42f)
                    reflectiveQuadTo(9.45f, 15.18f)
                    quadToRelative(0.51f, -0.9f, 1.46f, -1.23f)
                    reflectiveQuadToRelative(1.82f, 0.18f)
                    quadToRelative(0.86f, 0.52f, 1.16f, 1.43f)
                    reflectiveQuadToRelative(-0.13f, 1.78f)
                    lineToRelative(-0.69f, 1.4f)
                    quadToRelative(-0.11f, 0.26f, -0.07f, 0.55f)
                    reflectiveQuadToRelative(0.23f, 0.48f)
                    reflectiveQuadToRelative(0.45f, 0.23f)
                    reflectiveQuadToRelative(0.49f, -0.11f)
                    close()
                    moveTo(11.99f, 11.99f)
                    close()
                }
            }.build()
            return _modeFan2!!
        }

    val PlaneContrails: ImageVector
        get() {
            if (_planeContrails != null) return _planeContrails!!
            _planeContrails = ImageVector.Builder(
                name = "plane_contrails",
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
                    moveTo(9.29f, 22.2f)
                    lineTo(7.67f, 20.59f)
                    lineTo(12.3f, 15.98f)
                    lineToRelative(1.59f, 1.6f)
                    lineTo(9.29f, 22.2f)
                    close()
                    moveToRelative(5.35f, 0f)
                    lineTo(13.05f, 20.59f)
                    lineToRelative(4.04f, -4.04f)
                    lineToRelative(1.61f, 1.59f)
                    lineTo(14.64f, 22.2f)
                    close()
                    moveTo(3.41f, 10.96f)
                    lineTo(1.8f, 9.37f)
                    lineTo(5.86f, 5.3f)
                    lineTo(7.45f, 6.92f)
                    lineTo(3.41f, 10.96f)
                    close()
                    moveToRelative(0f, 5.38f)
                    lineTo(1.8f, 14.72f)
                    lineToRelative(4.62f, -4.6f)
                    lineToRelative(1.6f, 1.6f)
                    lineToRelative(-4.6f, 4.62f)
                    close()
                    moveToRelative(15.6f, -0.63f)
                    lineTo(16.61f, 9.7f)
                    lineToRelative(-1.77f, 1.77f)
                    lineToRelative(0.47f, 2.36f)
                    lineTo(13.96f, 15.2f)
                    lineTo(12.11f, 11.87f)
                    lineTo(8.8f, 10.04f)
                    lineTo(10.15f, 8.67f)
                    lineToRelative(2.37f, 0.47f)
                    lineTo(14.29f, 7.38f)
                    lineTo(8.28f, 4.98f)
                    lineTo(9.98f, 3.37f)
                    lineToRelative(7.2f, 1.13f)
                    lineTo(19.42f, 2.29f)
                    quadTo(19.66f, 2.04f, 19.96f, 1.92f)
                    reflectiveQuadTo(20.57f, 1.8f)
                    reflectiveQuadToRelative(0.6f, 0.12f)
                    reflectiveQuadToRelative(0.54f, 0.36f)
                    quadToRelative(0.25f, 0.22f, 0.37f, 0.52f)
                    reflectiveQuadToRelative(0.12f, 0.6f)
                    reflectiveQuadTo(22.08f, 4.02f)
                    reflectiveQuadTo(21.72f, 4.58f)
                    lineTo(19.48f, 6.8f)
                    lineTo(20.61f, 14f)
                    lineToRelative(-1.59f, 1.7f)
                    close()
                }
            }.build()
            return _planeContrails!!
        }

    val ReadinessScore: ImageVector
        get() {
            if (_readinessScore != null) return _readinessScore!!
            _readinessScore = ImageVector.Builder(
                name = "readiness_score",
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
                    moveTo(7.33f, 21.22f)
                    quadTo(6.4f, 21.2f, 5.55f, 20.76f)
                    reflectiveQuadTo(3.97f, 19.44f)
                    quadTo(2.95f, 18.22f, 2.37f, 16.52f)
                    reflectiveQuadTo(1.8f, 13.03f)
                    quadToRelative(0f, -2.12f, 0.8f, -3.99f)
                    reflectiveQuadTo(4.78f, 5.79f)
                    reflectiveQuadTo(8.02f, 3.6f)
                    reflectiveQuadTo(12f, 2.8f)
                    reflectiveQuadToRelative(3.98f, 0.81f)
                    reflectiveQuadToRelative(3.24f, 2.22f)
                    reflectiveQuadToRelative(2.18f, 3.3f)
                    reflectiveQuadToRelative(0.8f, 4.06f)
                    quadToRelative(0f, 1.97f, -0.65f, 3.69f)
                    reflectiveQuadToRelative(-1.83f, 2.89f)
                    quadToRelative(-0.72f, 0.71f, -1.52f, 1.08f)
                    reflectiveQuadToRelative(-1.62f, 0.37f)
                    quadToRelative(-0.46f, 0f, -0.93f, -0.12f)
                    reflectiveQuadTo(14.73f, 20.76f)
                    lineTo(13.31f, 20.05f)
                    quadTo(13.01f, 19.9f, 12.69f, 19.83f)
                    reflectiveQuadTo(11.99f, 19.75f)
                    reflectiveQuadTo(11.3f, 19.83f)
                    reflectiveQuadToRelative(-0.63f, 0.23f)
                    lineTo(9.26f, 20.76f)
                    quadTo(8.78f, 21.01f, 8.3f, 21.13f)
                    reflectiveQuadToRelative(-0.97f, 0.1f)
                    close()
                    moveToRelative(0.05f, -2.2f)
                    quadToRelative(0.22f, 0f, 0.44f, -0.05f)
                    reflectiveQuadTo(8.27f, 18.8f)
                    lineTo(9.68f, 18.09f)
                    quadToRelative(0.54f, -0.28f, 1.12f, -0.41f)
                    reflectiveQuadToRelative(1.17f, -0.13f)
                    reflectiveQuadToRelative(1.18f, 0.13f)
                    reflectiveQuadToRelative(1.12f, 0.41f)
                    lineToRelative(1.44f, 0.71f)
                    quadToRelative(0.22f, 0.12f, 0.43f, 0.17f)
                    reflectiveQuadToRelative(0.43f, 0.05f)
                    quadToRelative(0.45f, 0f, 0.86f, -0.24f)
                    reflectiveQuadToRelative(0.83f, -0.73f)
                    quadToRelative(0.81f, -0.95f, 1.26f, -2.28f)
                    reflectiveQuadToRelative(0.45f, -2.74f)
                    quadToRelative(0f, -3.35f, -2.33f, -5.69f)
                    reflectiveQuadTo(12f, 5.01f)
                    reflectiveQuadTo(6.33f, 7.36f)
                    reflectiveQuadToRelative(-2.33f, 5.7f)
                    quadToRelative(0f, 1.43f, 0.46f, 2.78f)
                    reflectiveQuadToRelative(1.29f, 2.28f)
                    quadToRelative(0.42f, 0.48f, 0.81f, 0.69f)
                    reflectiveQuadToRelative(0.82f, 0.21f)
                    close()
                    moveTo(12f, 12f)
                    close()
                    moveToRelative(1.51f, 2.51f)
                    quadTo(14.14f, 13.88f, 14.14f, 13f)
                    quadToRelative(0f, -0.2f, -0.04f, -0.4f)
                    reflectiveQuadToRelative(-0.11f, -0.4f)
                    lineTo(15.13f, 10.7f)
                    quadToRelative(0.23f, 0.31f, 0.4f, 0.65f)
                    reflectiveQuadToRelative(0.28f, 0.74f)
                    horizontalLineToRelative(2.26f)
                    quadTo(17.67f, 9.79f, 15.96f, 8.32f)
                    reflectiveQuadTo(12f, 6.85f)
                    reflectiveQuadTo(8.02f, 8.33f)
                    reflectiveQuadTo(5.93f, 12.1f)
                    horizontalLineTo(8.19f)
                    quadTo(8.54f, 10.73f, 9.6f, 9.9f)
                    reflectiveQuadTo(12f, 9.06f)
                    quadToRelative(0.39f, 0f, 0.73f, 0.07f)
                    reflectiveQuadToRelative(0.67f, 0.2f)
                    lineToRelative(-1.16f, 1.56f)
                    quadToRelative(-0.05f, 0f, -0.12f, -0.01f)
                    reflectiveQuadTo(12f, 10.86f)
                    quadToRelative(-0.88f, 0f, -1.51f, 0.63f)
                    reflectiveQuadTo(9.86f, 13f)
                    reflectiveQuadToRelative(0.63f, 1.51f)
                    reflectiveQuadTo(12f, 15.14f)
                    reflectiveQuadToRelative(1.51f, -0.63f)
                    close()
                }
            }.build()
            return _readinessScore!!
        }

    val ArrowCircleDown: ImageVector
        get() {
            if (_arrowCircleDown != null) return _arrowCircleDown!!
            _arrowCircleDown = arrowCircle("arrow_circle_down", up = false)
            return _arrowCircleDown!!
        }

    val ArrowCircleUp: ImageVector
        get() {
            if (_arrowCircleUp != null) return _arrowCircleUp!!
            _arrowCircleUp = arrowCircle("arrow_circle_up", up = true)
            return _arrowCircleUp!!
        }

    val ExpandCircleUp: ImageVector
        get() {
            if (_expandCircleUp != null) return _expandCircleUp!!
            _expandCircleUp = expandCircle("expand_circle_up", up = true)
            return _expandCircleUp!!
        }

    val ExpandCircleDown: ImageVector
        get() {
            if (_expandCircleDown != null) return _expandCircleDown!!
            _expandCircleDown = expandCircle("expand_circle_down", up = false)
            return _expandCircleDown!!
        }

    val FilterAlt: ImageVector
        get() {
            if (_filterAlt != null) return _filterAlt!!
            _filterAlt = ImageVector.Builder(
                name = "filter_alt",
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
                    moveTo(11f, 20.2f)
                    quadToRelative(-0.5f, 0f, -0.85f, -0.35f)
                    reflectiveQuadTo(9.8f, 19f)
                    verticalLineTo(13.07f)
                    lineTo(4.04f, 5.72f)
                    quadTo(3.59f, 5.12f, 3.91f, 4.46f)
                    reflectiveQuadTo(5f, 3.8f)
                    horizontalLineTo(19f)
                    quadToRelative(0.78f, 0f, 1.09f, 0.66f)
                    reflectiveQuadTo(19.96f, 5.72f)
                    lineTo(14.2f, 13.07f)
                    verticalLineToRelative(5.99f)
                    quadToRelative(0f, 0.48f, -0.33f, 0.81f)
                    reflectiveQuadTo(13.07f, 20.2f)
                    horizontalLineTo(11f)
                    close()
                    moveToRelative(1f, -8.02f)
                    lineTo(16.79f, 6.07f)
                    horizontalLineTo(7.21f)
                    lineTo(12f, 12.18f)
                    close()
                    moveToRelative(0f, 0f)
                    close()
                }
            }.build()
            return _filterAlt!!
        }

    val ChangeCircle: ImageVector
        get() {
            if (_changeCircle != null) return _changeCircle!!
            _changeCircle = ImageVector.Builder(
                name = "change_circle",
                defaultWidth = 24.dp,
                defaultHeight = 24.dp,
                viewportWidth = 24f,
                viewportHeight = 24f,
            ).apply {
                path(
                    fill = SolidColor(Color.Black),
                    pathFillType = PathFillType.NonZero,
                ) {
                    moveTo(12f, 22.2f)
                    quadToRelative(-2.12f, 0f, -3.98f, -0.8f)
                    reflectiveQuadTo(4.78f, 19.22f)
                    reflectiveQuadTo(2.6f, 15.98f)
                    reflectiveQuadTo(1.8f, 12f)
                    reflectiveQuadTo(2.6f, 8.02f)
                    reflectiveQuadTo(4.78f, 4.78f)
                    reflectiveQuadTo(8.02f, 2.6f)
                    reflectiveQuadTo(12f, 1.8f)
                    reflectiveQuadToRelative(3.98f, 0.8f)
                    reflectiveQuadToRelative(3.24f, 2.18f)
                    reflectiveQuadTo(21.4f, 8.02f)
                    reflectiveQuadTo(22.2f, 12f)
                    reflectiveQuadToRelative(-0.8f, 3.98f)
                    reflectiveQuadToRelative(-2.18f, 3.24f)
                    reflectiveQuadTo(15.98f, 21.4f)
                    reflectiveQuadTo(12f, 22.2f)
                    close()
                    moveToRelative(0f, -2.28f)
                    quadToRelative(3.33f, 0f, 5.63f, -2.3f)
                    reflectiveQuadTo(19.93f, 12f)
                    reflectiveQuadTo(17.63f, 6.37f)
                    reflectiveQuadTo(12f, 4.07f)
                    reflectiveQuadTo(6.37f, 6.37f)
                    reflectiveQuadTo(4.07f, 12f)
                    reflectiveQuadToRelative(2.3f, 5.63f)
                    reflectiveQuadTo(12f, 19.93f)
                    close()
                    moveTo(8.2f, 13.9f)
                    horizontalLineToRelative(5.3f)
                    lineToRelative(-1.55f, 1.55f)
                    lineToRelative(1.56f, 1.56f)
                    lineTo(17.72f, 12.8f)
                    lineToRelative(-4.21f, -4.21f)
                    lineToRelative(-1.56f, 1.56f)
                    lineToRelative(1.55f, 1.55f)
                    horizontalLineTo(8.2f)
                    verticalLineToRelative(2.2f)
                    close()
                    moveTo(10.49f, 7f)
                    lineTo(6.28f, 11.2f)
                    lineToRelative(4.21f, 4.21f)
                    lineToRelative(1.56f, -1.56f)
                    lineToRelative(-1.55f, -1.55f)
                    horizontalLineToRelative(5.3f)
                    verticalLineToRelative(-2.2f)
                    horizontalLineToRelative(-5.3f)
                    lineToRelative(1.55f, -1.55f)
                    lineTo(10.49f, 7f)
                    close()
                }
            }.build()
            return _changeCircle!!
        }

    val Brightness6: ImageVector
        get() {
            if (_brightness6 != null) return _brightness6!!
            _brightness6 = ImageVector.Builder(
                name = "brightness_6",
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
                    moveTo(12f, 23.53f)
                    lineTo(8.62f, 20.2f)
                    horizontalLineTo(3.8f)
                    verticalLineTo(15.38f)
                    lineTo(0.47f, 12f)
                    lineTo(3.8f, 8.62f)
                    verticalLineTo(3.8f)
                    horizontalLineTo(8.62f)
                    lineTo(12f, 0.47f)
                    lineTo(15.38f, 3.8f)
                    horizontalLineTo(20.2f)
                    verticalLineTo(8.62f)
                    lineTo(23.53f, 12f)
                    lineTo(20.2f, 15.38f)
                    verticalLineTo(20.2f)
                    horizontalLineTo(15.38f)
                    lineTo(12f, 23.53f)
                    close()
                    moveToRelative(0f, -6.6f)
                    quadToRelative(2.05f, 0f, 3.49f, -1.44f)
                    reflectiveQuadTo(16.93f, 12f)
                    reflectiveQuadTo(15.49f, 8.51f)
                    reflectiveQuadTo(12f, 7.07f)
                    verticalLineToRelative(9.86f)
                    close()
                    moveToRelative(0f, 3.42f)
                    lineToRelative(2.42f, -2.42f)
                    horizontalLineToRelative(3.51f)
                    verticalLineTo(14.42f)
                    lineTo(20.34f, 12f)
                    lineTo(17.93f, 9.58f)
                    verticalLineTo(6.07f)
                    horizontalLineTo(14.42f)
                    lineTo(12f, 3.66f)
                    lineTo(9.58f, 6.07f)
                    horizontalLineTo(6.07f)
                    verticalLineTo(9.58f)
                    lineTo(3.66f, 12f)
                    lineToRelative(2.42f, 2.42f)
                    verticalLineToRelative(3.51f)
                    horizontalLineTo(9.58f)
                    lineTo(12f, 20.34f)
                    close()
                    moveTo(12f, 12f)
                    close()
                }
            }.build()
            return _brightness6!!
        }

    val Brightness4: ImageVector
        get() {
            if (_brightness4 != null) return _brightness4!!
            _brightness4 = ImageVector.Builder(
                name = "brightness_4",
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
                    moveTo(12f, 22.2f)
                    quadToRelative(-2.12f, 0f, -3.98f, -0.8f)
                    reflectiveQuadTo(4.78f, 19.22f)
                    reflectiveQuadTo(2.6f, 15.98f)
                    reflectiveQuadTo(1.8f, 12f)
                    reflectiveQuadTo(2.6f, 8.02f)
                    reflectiveQuadTo(4.78f, 4.78f)
                    reflectiveQuadTo(8.02f, 2.6f)
                    reflectiveQuadTo(12f, 1.8f)
                    reflectiveQuadToRelative(3.98f, 0.8f)
                    reflectiveQuadToRelative(3.24f, 2.18f)
                    reflectiveQuadTo(21.4f, 8.02f)
                    reflectiveQuadTo(22.2f, 12f)
                    reflectiveQuadToRelative(-0.8f, 3.98f)
                    reflectiveQuadToRelative(-2.18f, 3.24f)
                    reflectiveQuadTo(15.98f, 21.4f)
                    reflectiveQuadTo(12f, 22.2f)
                    close()
                    moveToRelative(0f, -2.28f)
                    quadToRelative(3.33f, 0f, 5.63f, -2.3f)
                    reflectiveQuadTo(19.93f, 12f)
                    reflectiveQuadTo(17.63f, 6.37f)
                    reflectiveQuadTo(12f, 4.07f)
                    close()
                    moveToRelative(0f, 0f)
                    verticalLineTo(4.07f)
                    quadToRelative(-3.33f, 0f, -5.63f, 2.3f)
                    reflectiveQuadTo(4.07f, 12f)
                    reflectiveQuadToRelative(2.3f, 5.63f)
                    reflectiveQuadTo(12f, 19.93f)
                    close()
                }
            }.build()
            return _brightness4!!
        }

    val Router: ImageVector
        get() = MaterialSymbols.Devices

    val ArticlePerson: ImageVector
        get() = MaterialSymbols.IdCard

    val PsychologyAlt: ImageVector
        get() = PasswallMaterialSymbols.SmartToy

    val Automation: ImageVector
        get() {
            if (_automation != null) return _automation!!
            _automation = ImageVector.Builder(
                name = "automation",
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
                    moveTo(12f, 22.2f)
                    quadToRelative(-2.12f, 0f, -3.98f, -0.8f)
                    reflectiveQuadTo(4.78f, 19.22f)
                    reflectiveQuadTo(2.6f, 15.98f)
                    reflectiveQuadTo(1.8f, 12f)
                    reflectiveQuadTo(2.6f, 8.02f)
                    reflectiveQuadTo(4.78f, 4.78f)
                    reflectiveQuadTo(8.02f, 2.6f)
                    reflectiveQuadTo(12f, 1.8f)
                    reflectiveQuadToRelative(3.98f, 0.8f)
                    reflectiveQuadToRelative(3.24f, 2.18f)
                    reflectiveQuadTo(21.4f, 8.02f)
                    reflectiveQuadTo(22.2f, 12f)
                    reflectiveQuadToRelative(-0.8f, 3.98f)
                    reflectiveQuadToRelative(-2.18f, 3.24f)
                    reflectiveQuadTo(15.98f, 21.4f)
                    reflectiveQuadTo(12f, 22.2f)
                    close()
                    moveToRelative(0f, -2.28f)
                    quadToRelative(3.33f, 0f, 5.63f, -2.3f)
                    reflectiveQuadTo(19.93f, 12f)
                    reflectiveQuadTo(17.63f, 6.37f)
                    reflectiveQuadTo(12f, 4.07f)
                    reflectiveQuadTo(6.37f, 6.37f)
                    reflectiveQuadTo(4.07f, 12f)
                    reflectiveQuadToRelative(2.3f, 5.63f)
                    reflectiveQuadTo(12f, 19.93f)
                    close()
                    moveTo(7.5f, 8.2f)
                    quadToRelative(-0.7f, 0f, -1.2f, -0.5f)
                    reflectiveQuadToRelative(-0.5f, -1.2f)
                    reflectiveQuadToRelative(0.5f, -1.2f)
                    reflectiveQuadToRelative(1.2f, -0.5f)
                    reflectiveQuadToRelative(1.2f, 0.5f)
                    reflectiveQuadToRelative(0.5f, 1.2f)
                    reflectiveQuadToRelative(-0.5f, 1.2f)
                    reflectiveQuadToRelative(-1.2f, 0.5f)
                    close()
                    moveTo(16.5f, 19.2f)
                    quadToRelative(-0.7f, 0f, -1.2f, -0.5f)
                    reflectiveQuadToRelative(-0.5f, -1.2f)
                    reflectiveQuadToRelative(0.5f, -1.2f)
                    reflectiveQuadToRelative(1.2f, -0.5f)
                    reflectiveQuadToRelative(1.2f, 0.5f)
                    reflectiveQuadToRelative(0.5f, 1.2f)
                    reflectiveQuadToRelative(-0.5f, 1.2f)
                    reflectiveQuadToRelative(-1.2f, 0.5f)
                    close()
                    moveTo(8.7f, 16.8f)
                    lineTo(7.2f, 15.3f)
                    lineToRelative(6.1f, -6.1f)
                    horizontalLineTo(10.6f)
                    verticalLineTo(7f)
                    horizontalLineToRelative(6.4f)
                    verticalLineToRelative(6.4f)
                    horizontalLineToRelative(-2.2f)
                    verticalLineToRelative(-2.7f)
                    close()
                }
            }.build()
            return _automation!!
        }

    val AirplaneTicket: ImageVector
        get() {
            if (_airplaneTicket != null) return _airplaneTicket!!
            _airplaneTicket = ImageVector.Builder(
                name = "airplane_ticket",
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
                    moveTo(8.88f, 15.65f)
                    lineToRelative(8.9f, -2.35f)
                    quadToRelative(0.38f, -0.1f, 0.56f, -0.46f)
                    reflectiveQuadTo(18.43f, 12.1f)
                    quadToRelative(-0.1f, -0.38f, -0.44f, -0.56f)
                    reflectiveQuadTo(17.28f, 11.45f)
                    lineTo(14.83f, 12.1f)
                    lineToRelative(-4f, -3.75f)
                    lineTo(9.43f, 8.7f)
                    lineToRelative(2.4f, 4.2f)
                    lineToRelative(-2.4f, 0.6f)
                    lineTo(8.18f, 12.55f)
                    lineTo(7.23f, 12.8f)
                    lineToRelative(1.65f, 2.85f)
                    close()
                    moveTo(19.93f, 20.2f)
                    horizontalLineTo(4.07f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(1.8f, 17.93f)
                    verticalLineTo(13.89f)
                    quadToRelative(0.82f, 0f, 1.41f, -0.55f)
                    reflectiveQuadTo(3.8f, 12f)
                    quadToRelative(0f, -0.8f, -0.59f, -1.35f)
                    reflectiveQuadTo(1.8f, 10.11f)
                    verticalLineTo(6.07f)
                    quadTo(1.8f, 5.13f, 2.46f, 4.46f)
                    reflectiveQuadTo(4.07f, 3.8f)
                    horizontalLineTo(19.93f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadTo(22.2f, 6.07f)
                    verticalLineTo(17.93f)
                    quadToRelative(0f, 0.94f, -0.67f, 1.61f)
                    reflectiveQuadTo(19.93f, 20.2f)
                    close()
                    moveToRelative(0f, -2.28f)
                    verticalLineTo(6.07f)
                    horizontalLineTo(4.07f)
                    verticalLineTo(8.52f)
                    quadTo(5f, 9.08f, 5.54f, 10f)
                    reflectiveQuadToRelative(0.53f, 2f)
                    reflectiveQuadTo(5.54f, 14f)
                    reflectiveQuadTo(4.07f, 15.48f)
                    verticalLineToRelative(2.45f)
                    horizontalLineTo(19.93f)
                    close()
                    moveTo(12f, 12f)
                    close()
                }
            }.build()
            return _airplaneTicket!!
        }

    val AllInclusive: ImageVector
        get() {
            if (_allInclusive != null) return _allInclusive!!
            _allInclusive = ImageVector.Builder(
                name = "all_inclusive",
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
                    moveTo(5.5f, 17.64f)
                    quadToRelative(-2.35f, 0f, -4f, -1.64f)
                    reflectiveQuadTo(-0.14f, 12f)
                    reflectiveQuadTo(1.5f, 8f)
                    reflectiveQuadToRelative(4f, -1.64f)
                    quadToRelative(0.95f, 0f, 1.82f, 0.33f)
                    reflectiveQuadTo(8.89f, 7.65f)
                    lineToRelative(1.62f, 1.47f)
                    lineToRelative(-1.7f, 1.54f)
                    lineTo(7.36f, 9.35f)
                    quadTo(6.98f, 9.02f, 6.5f, 8.83f)
                    reflectiveQuadTo(5.5f, 8.64f)
                    quadToRelative(-1.4f, 0f, -2.38f, 0.98f)
                    reflectiveQuadTo(2.14f, 12f)
                    reflectiveQuadToRelative(0.98f, 2.38f)
                    reflectiveQuadTo(5.5f, 15.36f)
                    quadToRelative(0.52f, 0f, 1f, -0.19f)
                    reflectiveQuadTo(7.36f, 14.65f)
                    lineToRelative(7.75f, -7f)
                    quadTo(15.8f, 7.03f, 16.68f, 6.7f)
                    reflectiveQuadTo(18.5f, 6.36f)
                    quadToRelative(2.35f, 0f, 4f, 1.64f)
                    reflectiveQuadToRelative(1.64f, 4f)
                    reflectiveQuadTo(22.5f, 16f)
                    reflectiveQuadToRelative(-4f, 1.64f)
                    quadToRelative(-0.95f, 0f, -1.82f, -0.33f)
                    reflectiveQuadTo(15.11f, 16.35f)
                    lineTo(13.49f, 14.89f)
                    lineToRelative(1.7f, -1.54f)
                    lineToRelative(1.45f, 1.3f)
                    quadToRelative(0.38f, 0.33f, 0.86f, 0.52f)
                    reflectiveQuadToRelative(1f, 0.19f)
                    quadToRelative(1.4f, 0f, 2.38f, -0.98f)
                    reflectiveQuadTo(21.86f, 12f)
                    reflectiveQuadTo(20.88f, 9.62f)
                    reflectiveQuadTo(18.5f, 8.64f)
                    quadToRelative(-0.52f, 0f, -1f, 0.19f)
                    reflectiveQuadTo(16.64f, 9.35f)
                    lineToRelative(-7.75f, 7f)
                    quadTo(8.2f, 16.97f, 7.32f, 17.3f)
                    reflectiveQuadTo(5.5f, 17.64f)
                    close()
                }
            }.build()
            return _allInclusive!!
        }

    private fun arrowCircle(name: String, up: Boolean): ImageVector =
        ImageVector.Builder(
            name = name,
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
                if (up) {
                    moveTo(10.86f, 16.21f)
                    horizontalLineToRelative(2.28f)
                    verticalLineToRelative(-4.1f)
                    lineToRelative(1.55f, 1.55f)
                    lineToRelative(1.6f, -1.59f)
                    lineTo(12f, 7.79f)
                    lineTo(7.71f, 12.07f)
                    lineToRelative(1.6f, 1.59f)
                    lineToRelative(1.55f, -1.55f)
                    verticalLineToRelative(4.1f)
                } else {
                    moveTo(12f, 16.21f)
                    lineToRelative(4.29f, -4.28f)
                    lineToRelative(-1.6f, -1.59f)
                    lineToRelative(-1.55f, 1.55f)
                    verticalLineTo(7.79f)
                    horizontalLineTo(10.86f)
                    verticalLineToRelative(4.1f)
                    lineTo(9.31f, 10.34f)
                    lineToRelative(-1.6f, 1.59f)
                    lineTo(12f, 16.21f)
                }
                close()
                moveTo(12f, 22.2f)
                quadToRelative(-2.12f, 0f, -3.98f, -0.8f)
                reflectiveQuadTo(4.78f, 19.22f)
                reflectiveQuadTo(2.6f, 15.98f)
                reflectiveQuadTo(1.8f, 12f)
                reflectiveQuadTo(2.6f, 8.02f)
                reflectiveQuadTo(4.78f, 4.78f)
                reflectiveQuadTo(8.02f, 2.6f)
                reflectiveQuadTo(12f, 1.8f)
                reflectiveQuadToRelative(3.98f, 0.8f)
                reflectiveQuadToRelative(3.24f, 2.18f)
                reflectiveQuadTo(21.4f, 8.02f)
                reflectiveQuadTo(22.2f, 12f)
                reflectiveQuadToRelative(-0.8f, 3.98f)
                reflectiveQuadToRelative(-2.18f, 3.24f)
                reflectiveQuadTo(15.98f, 21.4f)
                reflectiveQuadTo(12f, 22.2f)
                close()
                moveToRelative(0f, -2.28f)
                quadToRelative(3.33f, 0f, 5.63f, -2.3f)
                reflectiveQuadTo(19.93f, 12f)
                reflectiveQuadTo(17.63f, 6.37f)
                reflectiveQuadTo(12f, 4.07f)
                reflectiveQuadTo(6.37f, 6.37f)
                reflectiveQuadTo(4.07f, 12f)
                reflectiveQuadToRelative(2.3f, 5.63f)
                reflectiveQuadTo(12f, 19.93f)
                close()
                moveTo(12f, 12f)
                close()
            }
        }.build()

    private fun expandCircle(name: String, up: Boolean): ImageVector =
        ImageVector.Builder(
            name = name,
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
                if (up) {
                    moveTo(8.93f, 14.56f)
                    lineTo(12f, 11.49f)
                    lineToRelative(3.08f, 3.08f)
                    lineTo(16.67f, 13f)
                    lineTo(12f, 8.34f)
                    lineTo(7.33f, 13f)
                    lineToRelative(1.59f, 1.56f)
                } else {
                    moveTo(12f, 15.66f)
                    lineTo(16.67f, 11f)
                    lineTo(15.08f, 9.44f)
                    lineTo(12f, 12.51f)
                    lineTo(8.93f, 9.44f)
                    lineTo(7.33f, 11f)
                    lineTo(12f, 15.66f)
                }
                close()
                moveTo(12f, 22.2f)
                quadToRelative(-2.12f, 0f, -3.98f, -0.8f)
                reflectiveQuadTo(4.78f, 19.22f)
                reflectiveQuadTo(2.6f, 15.98f)
                reflectiveQuadTo(1.8f, 12f)
                reflectiveQuadTo(2.6f, 8.02f)
                reflectiveQuadTo(4.78f, 4.78f)
                reflectiveQuadTo(8.02f, 2.6f)
                reflectiveQuadTo(12f, 1.8f)
                reflectiveQuadToRelative(3.98f, 0.8f)
                reflectiveQuadToRelative(3.24f, 2.18f)
                reflectiveQuadTo(21.4f, 8.02f)
                reflectiveQuadTo(22.2f, 12f)
                reflectiveQuadToRelative(-0.8f, 3.98f)
                reflectiveQuadToRelative(-2.18f, 3.24f)
                reflectiveQuadTo(15.98f, 21.4f)
                reflectiveQuadTo(12f, 22.2f)
                close()
                moveToRelative(0f, -2.28f)
                quadToRelative(3.33f, 0f, 5.63f, -2.3f)
                reflectiveQuadTo(19.93f, 12f)
                reflectiveQuadTo(17.63f, 6.37f)
                reflectiveQuadTo(12f, 4.07f)
                reflectiveQuadTo(6.37f, 6.37f)
                reflectiveQuadTo(4.07f, 12f)
                reflectiveQuadToRelative(2.3f, 5.63f)
                reflectiveQuadTo(12f, 19.93f)
                close()
                moveTo(12f, 12f)
                close()
            }
        }.build()
}

private var _readinessScore: ImageVector? = null
private var _arrowCircleDown: ImageVector? = null
private var _arrowCircleUp: ImageVector? = null
private var _expandCircleUp: ImageVector? = null
private var _expandCircleDown: ImageVector? = null
private var _filterAlt: ImageVector? = null
private var _changeCircle: ImageVector? = null
private var _brightness6: ImageVector? = null
private var _brightness4: ImageVector? = null
private var _automation: ImageVector? = null
private var _travel: ImageVector? = null
private var _commit: ImageVector? = null
private var _modeFan2: ImageVector? = null
private var _planeContrails: ImageVector? = null
private var _airplaneTicket: ImageVector? = null
private var _allInclusive: ImageVector? = null
