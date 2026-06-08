package com.hg.openwrtmanager.compose

import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.PathFillType
import androidx.compose.ui.graphics.SolidColor
import androidx.compose.ui.graphics.StrokeCap
import androidx.compose.ui.graphics.StrokeJoin
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.graphics.vector.path
import androidx.compose.ui.unit.dp

object MaterialSymbols {
    val Graph3: ImageVector
        get() {
            if (_graph3 != null) return _graph3!!
            _graph3 = ImageVector.Builder(
                name = "graph_3",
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
                    quadToRelative(-1.32f, 0f, -2.23f, -0.92f)
                    reflectiveQuadTo(8.84f, 19.05f)
                    quadToRelative(0f, -0.12f, 0.01f, -0.25f)
                    reflectiveQuadTo(8.89f, 18.54f)
                    lineTo(6.98f, 17.45f)
                    quadTo(6.57f, 17.8f, 6.05f, 17.99f)
                    reflectiveQuadToRelative(-1.1f, 0.19f)
                    quadToRelative(-1.31f, 0f, -2.24f, -0.92f)
                    reflectiveQuadTo(1.8f, 15.02f)
                    reflectiveQuadTo(2.72f, 12.79f)
                    reflectiveQuadTo(4.95f, 11.87f)
                    quadToRelative(0.62f, 0f, 1.17f, 0.23f)
                    reflectiveQuadToRelative(0.99f, 0.64f)
                    lineTo(9.98f, 11.28f)
                    quadTo(9.93f, 10.74f, 10.06f, 10.22f)
                    reflectiveQuadTo(10.51f, 9.25f)
                    lineTo(9.71f, 8.02f)
                    quadTo(9.53f, 8.07f, 9.35f, 8.09f)
                    reflectiveQuadTo(8.98f, 8.11f)
                    quadTo(7.66f, 8.11f, 6.74f, 7.19f)
                    reflectiveQuadTo(5.82f, 4.95f)
                    reflectiveQuadTo(6.74f, 2.72f)
                    reflectiveQuadTo(8.98f, 1.8f)
                    reflectiveQuadToRelative(2.23f, 0.92f)
                    reflectiveQuadToRelative(0.92f, 2.24f)
                    quadToRelative(0f, 0.51f, -0.16f, 0.98f)
                    reflectiveQuadTo(11.54f, 6.79f)
                    lineTo(12.35f, 8f)
                    quadToRelative(0.2f, -0.05f, 0.38f, -0.07f)
                    reflectiveQuadTo(13.11f, 7.9f)
                    quadToRelative(0.39f, 0f, 0.74f, 0.09f)
                    reflectiveQuadToRelative(0.67f, 0.26f)
                    lineTo(16.07f, 6.97f)
                    quadTo(15.99f, 6.73f, 15.94f, 6.48f)
                    reflectiveQuadTo(15.89f, 5.96f)
                    quadToRelative(0f, -1.31f, 0.92f, -2.24f)
                    reflectiveQuadTo(19.05f, 2.8f)
                    reflectiveQuadToRelative(2.23f, 0.92f)
                    reflectiveQuadTo(22.2f, 5.96f)
                    reflectiveQuadTo(21.28f, 8.19f)
                    reflectiveQuadTo(19.05f, 9.11f)
                    quadTo(18.61f, 9.11f, 18.22f, 9f)
                    reflectiveQuadTo(17.48f, 8.68f)
                    lineToRelative(-1.44f, 1.2f)
                    quadToRelative(0.12f, 0.27f, 0.18f, 0.57f)
                    reflectiveQuadToRelative(0.06f, 0.61f)
                    quadToRelative(0f, 1.31f, -0.92f, 2.24f)
                    reflectiveQuadToRelative(-2.24f, 0.92f)
                    quadToRelative(-0.64f, 0f, -1.21f, -0.24f)
                    reflectiveQuadTo(10.9f, 13.31f)
                    lineTo(8.09f, 14.71f)
                    quadToRelative(0.04f, 0.2f, 0.03f, 0.4f)
                    reflectiveQuadToRelative(-0.05f, 0.4f)
                    lineToRelative(1.93f, 1.1f)
                    quadToRelative(0.41f, -0.35f, 0.92f, -0.54f)
                    reflectiveQuadTo(12f, 15.89f)
                    quadToRelative(1.31f, 0f, 2.24f, 0.92f)
                    reflectiveQuadToRelative(0.92f, 2.24f)
                    reflectiveQuadToRelative(-0.92f, 2.23f)
                    reflectiveQuadTo(12f, 22.2f)
                    close()
                    moveTo(4.95f, 15.96f)
                    quadToRelative(0.4f, 0f, 0.67f, -0.27f)
                    reflectiveQuadTo(5.89f, 15.02f)
                    reflectiveQuadTo(5.62f, 14.35f)
                    reflectiveQuadTo(4.95f, 14.08f)
                    reflectiveQuadTo(4.28f, 14.35f)
                    reflectiveQuadTo(4.01f, 15.02f)
                    reflectiveQuadToRelative(0.27f, 0.67f)
                    reflectiveQuadToRelative(0.67f, 0.27f)
                    close()
                    moveTo(8.98f, 5.89f)
                    quadToRelative(0.4f, 0f, 0.67f, -0.27f)
                    reflectiveQuadTo(9.92f, 4.95f)
                    reflectiveQuadTo(9.65f, 4.28f)
                    reflectiveQuadTo(8.98f, 4.01f)
                    reflectiveQuadTo(8.31f, 4.28f)
                    reflectiveQuadTo(8.04f, 4.95f)
                    reflectiveQuadTo(8.31f, 5.62f)
                    reflectiveQuadTo(8.98f, 5.89f)
                    close()
                    moveTo(12f, 19.99f)
                    quadToRelative(0.4f, 0f, 0.67f, -0.27f)
                    reflectiveQuadToRelative(0.27f, -0.67f)
                    reflectiveQuadTo(12.67f, 18.38f)
                    reflectiveQuadTo(12f, 18.11f)
                    reflectiveQuadToRelative(-0.67f, 0.27f)
                    reflectiveQuadToRelative(-0.27f, 0.67f)
                    reflectiveQuadToRelative(0.27f, 0.67f)
                    reflectiveQuadTo(12f, 19.99f)
                    close()
                    moveToRelative(1.09f, -7.99f)
                    quadToRelative(0.4f, 0f, 0.67f, -0.27f)
                    reflectiveQuadToRelative(0.27f, -0.67f)
                    reflectiveQuadTo(13.76f, 10.38f)
                    reflectiveQuadTo(13.09f, 10.11f)
                    reflectiveQuadToRelative(-0.67f, 0.27f)
                    reflectiveQuadToRelative(-0.27f, 0.67f)
                    reflectiveQuadToRelative(0.27f, 0.67f)
                    reflectiveQuadToRelative(0.67f, 0.27f)
                    close()
                    moveTo(19.05f, 6.9f)
                    quadToRelative(0.4f, 0f, 0.67f, -0.27f)
                    reflectiveQuadTo(19.99f, 5.96f)
                    reflectiveQuadTo(19.72f, 5.29f)
                    reflectiveQuadTo(19.05f, 5.02f)
                    reflectiveQuadTo(18.38f, 5.29f)
                    reflectiveQuadTo(18.11f, 5.96f)
                    reflectiveQuadToRelative(0.27f, 0.67f)
                    reflectiveQuadTo(19.05f, 6.9f)
                    close()
                }
            }.build()
            return _graph3!!
        }

    val Devices: ImageVector
        get() {
            if (_devices != null) return _devices!!
            _devices = ImageVector.Builder(
                name = "devices",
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
                    moveTo(11.89f, 10.36f)
                    close()
                    moveTo(1.8f, 20.2f)
                    verticalLineTo(17.93f)
                    horizontalLineToRelative(10.1f)
                    verticalLineTo(20.2f)
                    horizontalLineTo(1.8f)
                    close()
                    moveTo(5.06f, 16.93f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(2.78f, 14.65f)
                    verticalLineTo(6.07f)
                    quadToRelative(0f, -0.94f, 0.67f, -1.61f)
                    reflectiveQuadTo(5.06f, 3.8f)
                    horizontalLineTo(18.93f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadToRelative(0.67f, 1.61f)
                    horizontalLineTo(5.06f)
                    verticalLineToRelative(8.58f)
                    horizontalLineToRelative(6.83f)
                    verticalLineToRelative(2.28f)
                    horizontalLineTo(5.06f)
                    close()
                    moveToRelative(14.99f, 1.12f)
                    verticalLineTo(10.23f)
                    horizontalLineToRelative(-4f)
                    verticalLineToRelative(7.82f)
                    horizontalLineToRelative(4f)
                    close()
                    moveTo(15.6f, 20.2f)
                    quadToRelative(-0.71f, 0f, -1.21f, -0.5f)
                    reflectiveQuadToRelative(-0.5f, -1.21f)
                    verticalLineTo(9.78f)
                    quadToRelative(0f, -0.71f, 0.5f, -1.21f)
                    reflectiveQuadTo(15.6f, 8.07f)
                    horizontalLineToRelative(4.9f)
                    quadToRelative(0.71f, 0f, 1.21f, 0.49f)
                    reflectiveQuadTo(22.2f, 9.78f)
                    verticalLineToRelative(8.72f)
                    quadToRelative(0f, 0.71f, -0.49f, 1.21f)
                    reflectiveQuadTo(20.5f, 20.2f)
                    horizontalLineTo(15.6f)
                    close()
                    moveToRelative(2.45f, -7.36f)
                    quadToRelative(0.35f, 0f, 0.58f, -0.24f)
                    reflectiveQuadToRelative(0.23f, -0.57f)
                    quadToRelative(0f, -0.35f, -0.23f, -0.58f)
                    reflectiveQuadTo(18.05f, 11.23f)
                    quadToRelative(-0.33f, 0f, -0.57f, 0.23f)
                    reflectiveQuadToRelative(-0.24f, 0.58f)
                    quadToRelative(0f, 0.33f, 0.24f, 0.57f)
                    reflectiveQuadToRelative(0.57f, 0.24f)
                    close()
                    moveToRelative(0f, 1.29f)
                    close()
                }
            }.build()
            return _devices!!
        }

    val IdCard: ImageVector
        get() {
            if (_idCard != null) return _idCard!!
            _idCard = ImageVector.Builder(
                name = "id_card",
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
                    moveTo(14.07f, 13.25f)
                    horizontalLineToRelative(4.86f)
                    verticalLineToRelative(-2.1f)
                    horizontalLineTo(14.07f)
                    verticalLineToRelative(2.1f)
                    close()
                    moveToRelative(0f, -3.1f)
                    horizontalLineToRelative(4.86f)
                    verticalLineTo(8.06f)
                    horizontalLineTo(14.07f)
                    verticalLineToRelative(2.1f)
                    close()
                    moveToRelative(-9f, 5.78f)
                    horizontalLineToRelative(8f)
                    verticalLineTo(15.51f)
                    quadToRelative(0f, -1.13f, -1.1f, -1.79f)
                    reflectiveQuadTo(9.07f, 13.06f)
                    reflectiveQuadToRelative(-2.9f, 0.66f)
                    reflectiveQuadToRelative(-1.1f, 1.79f)
                    verticalLineToRelative(0.43f)
                    close()
                    moveToRelative(5.41f, -4.47f)
                    quadToRelative(0.59f, -0.59f, 0.59f, -1.41f)
                    reflectiveQuadTo(10.48f, 8.65f)
                    reflectiveQuadTo(9.07f, 8.06f)
                    reflectiveQuadTo(7.66f, 8.65f)
                    reflectiveQuadTo(7.07f, 10.06f)
                    reflectiveQuadToRelative(0.59f, 1.41f)
                    reflectiveQuadToRelative(1.41f, 0.59f)
                    reflectiveQuadToRelative(1.41f, -0.59f)
                    close()
                    moveTo(4.07f, 20.2f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(1.8f, 17.93f)
                    verticalLineTo(6.07f)
                    quadTo(1.8f, 5.13f, 2.46f, 4.46f)
                    reflectiveQuadTo(4.07f, 3.8f)
                    horizontalLineTo(19.93f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadTo(22.2f, 6.07f)
                    verticalLineTo(17.93f)
                    quadToRelative(0f, 0.94f, -0.67f, 1.61f)
                    reflectiveQuadTo(19.93f, 20.2f)
                    horizontalLineTo(4.07f)
                    close()
                    moveToRelative(0f, -2.28f)
                    horizontalLineTo(19.93f)
                    verticalLineTo(6.07f)
                    horizontalLineTo(4.07f)
                    verticalLineTo(17.93f)
                    close()
                    moveToRelative(0f, 0f)
                    verticalLineTo(6.07f)
                    verticalLineTo(17.93f)
                    close()
                }
            }.build()
            return _idCard!!
        }

    val NestWifiPoint: ImageVector
        get() {
            if (_nestWifiPoint != null) return _nestWifiPoint!!
            _nestWifiPoint = ImageVector.Builder(
                name = "nest_wifi_point",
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
                    moveTo(8.93f, 5.07f)
                    quadTo(7.33f, 5.07f, 6.2f, 6.2f)
                    reflectiveQuadTo(5.07f, 8.93f)
                    verticalLineToRelative(5.72f)
                    horizontalLineTo(18.93f)
                    verticalLineTo(8.93f)
                    quadToRelative(0f, -1.6f, -1.13f, -2.73f)
                    reflectiveQuadTo(15.07f, 5.07f)
                    horizontalLineTo(8.93f)
                    close()
                    moveTo(8.94f, 21.2f)
                    quadToRelative(-2.56f, 0f, -4.35f, -1.79f)
                    reflectiveQuadTo(2.8f, 15.06f)
                    verticalLineTo(8.93f)
                    quadTo(2.8f, 6.37f, 4.59f, 4.59f)
                    reflectiveQuadTo(8.94f, 2.8f)
                    horizontalLineToRelative(6.13f)
                    quadToRelative(2.56f, 0f, 4.34f, 1.79f)
                    reflectiveQuadTo(21.2f, 8.93f)
                    verticalLineToRelative(6.13f)
                    quadToRelative(0f, 2.56f, -1.79f, 4.35f)
                    reflectiveQuadTo(15.07f, 21.2f)
                    horizontalLineTo(8.94f)
                    close()
                    moveTo(8.95f, 18.93f)
                    quadToRelative(0f, -0.42f, 0.29f, -0.71f)
                    reflectiveQuadTo(9.95f, 17.93f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    horizontalLineToRelative(2.1f)
                    quadToRelative(0f, -0.42f, 0.29f, -0.71f)
                    reflectiveQuadToRelative(0.71f, -0.29f)
                    reflectiveQuadToRelative(0.71f, 0.29f)
                    reflectiveQuadToRelative(0.29f, 0.71f)
                    quadToRelative(1.13f, 0f, 2f, -0.55f)
                    reflectiveQuadToRelative(1.39f, -1.45f)
                    horizontalLineTo(17.09f)
                    quadToRelative(0f, 0.43f, -0.29f, 0.71f)
                    reflectiveQuadToRelative(-0.71f, 0.29f)
                    reflectiveQuadTo(15.38f, 17.64f)
                    reflectiveQuadTo(15.09f, 16.93f)
                    horizontalLineTo(13f)
                    quadToRelative(0f, 0.43f, -0.29f, 0.71f)
                    reflectiveQuadTo(12f, 17.93f)
                    reflectiveQuadTo(11.29f, 17.64f)
                    reflectiveQuadTo(11f, 16.93f)
                    horizontalLineTo(8.91f)
                    quadToRelative(0f, 0.43f, -0.29f, 0.71f)
                    reflectiveQuadTo(7.91f, 17.93f)
                    reflectiveQuadTo(7.2f, 17.64f)
                    reflectiveQuadTo(6.91f, 16.93f)
                    horizontalLineTo(5.56f)
                    quadToRelative(0.51f, 0.9f, 1.38f, 1.45f)
                    reflectiveQuadToRelative(2.01f, 0.55f)
                    close()
                    moveTo(8.93f, 14.65f)
                    horizontalLineToRelative(6.14f)
                    quadToRelative(1.59f, 0f, 2.73f, 0f)
                    reflectiveQuadToRelative(1.13f, 0f)
                    horizontalLineTo(5.07f)
                    quadToRelative(0f, 0f, 1.13f, 0f)
                    reflectiveQuadToRelative(2.73f, 0f)
                    close()
                }
            }.build()
            return _nestWifiPoint!!
        }

    val Settings: ImageVector
        get() {
            if (_settings != null) return _settings!!
            _settings = ImageVector.Builder(
                name = "settings",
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
                    moveTo(9.08f, 22.2f)
                    lineTo(8.66f, 18.94f)
                    quadTo(8.39f, 18.83f, 8.14f, 18.68f)
                    reflectiveQuadTo(7.65f, 18.36f)
                    lineTo(4.62f, 19.64f)
                    lineTo(1.69f, 14.57f)
                    lineTo(4.31f, 12.58f)
                    quadTo(4.29f, 12.43f, 4.29f, 12.29f)
                    reflectiveQuadTo(4.29f, 12f)
                    reflectiveQuadToRelative(0f, -0.29f)
                    reflectiveQuadTo(4.31f, 11.42f)
                    lineTo(1.69f, 9.43f)
                    lineTo(4.62f, 4.37f)
                    lineTo(7.66f, 5.65f)
                    quadTo(7.9f, 5.48f, 8.15f, 5.33f)
                    reflectiveQuadTo(8.66f, 5.07f)
                    lineTo(9.08f, 1.8f)
                    horizontalLineToRelative(5.85f)
                    lineToRelative(0.41f, 3.28f)
                    quadToRelative(0.28f, 0.11f, 0.53f, 0.26f)
                    reflectiveQuadToRelative(0.49f, 0.32f)
                    lineTo(19.38f, 4.37f)
                    lineToRelative(2.93f, 5.06f)
                    lineToRelative(-2.63f, 1.99f)
                    quadToRelative(0.02f, 0.15f, 0.02f, 0.29f)
                    reflectiveQuadToRelative(0f, 0.29f)
                    reflectiveQuadToRelative(-0f, 0.29f)
                    reflectiveQuadToRelative(-0.04f, 0.29f)
                    lineToRelative(2.63f, 1.99f)
                    lineToRelative(-2.94f, 5.07f)
                    lineTo(16.34f, 18.36f)
                    quadToRelative(-0.24f, 0.17f, -0.49f, 0.32f)
                    reflectiveQuadToRelative(-0.51f, 0.26f)
                    lineTo(14.92f, 22.2f)
                    horizontalLineTo(9.08f)
                    close()
                    moveToRelative(1.99f, -2.28f)
                    horizontalLineTo(12.9f)
                    lineToRelative(0.36f, -2.64f)
                    quadToRelative(0.78f, -0.2f, 1.46f, -0.59f)
                    reflectiveQuadToRelative(1.23f, -0.96f)
                    lineToRelative(2.47f, 1.03f)
                    lineToRelative(0.9f, -1.59f)
                    lineTo(17.19f, 13.55f)
                    quadToRelative(0.13f, -0.36f, 0.18f, -0.76f)
                    reflectiveQuadTo(17.42f, 12f)
                    reflectiveQuadTo(17.37f, 11.2f)
                    reflectiveQuadTo(17.19f, 10.45f)
                    lineTo(19.33f, 8.83f)
                    lineTo(18.41f, 7.24f)
                    lineTo(15.95f, 8.29f)
                    quadTo(15.4f, 7.7f, 14.72f, 7.3f)
                    reflectiveQuadTo(13.26f, 6.71f)
                    lineTo(12.93f, 4.07f)
                    horizontalLineTo(11.08f)
                    lineTo(10.75f, 6.7f)
                    quadTo(9.95f, 6.9f, 9.27f, 7.29f)
                    reflectiveQuadTo(8.04f, 8.26f)
                    lineTo(5.58f, 7.24f)
                    lineTo(4.67f, 8.83f)
                    lineTo(6.8f, 10.41f)
                    quadTo(6.67f, 10.8f, 6.62f, 11.19f)
                    reflectiveQuadTo(6.56f, 12f)
                    quadToRelative(0f, 0.41f, 0.06f, 0.79f)
                    reflectiveQuadTo(6.8f, 13.57f)
                    lineToRelative(-2.13f, 1.6f)
                    lineToRelative(0.91f, 1.59f)
                    lineTo(8.04f, 15.72f)
                    quadTo(8.59f, 16.3f, 9.28f, 16.7f)
                    reflectiveQuadToRelative(1.47f, 0.6f)
                    lineToRelative(0.32f, 2.63f)
                    close()
                    moveTo(12.03f, 15.5f)
                    quadToRelative(1.45f, 0f, 2.47f, -1.03f)
                    reflectiveQuadTo(15.53f, 12f)
                    reflectiveQuadTo(14.51f, 9.52f)
                    reflectiveQuadTo(12.03f, 8.5f)
                    quadToRelative(-1.47f, 0f, -2.48f, 1.02f)
                    reflectiveQuadTo(8.53f, 12f)
                    reflectiveQuadToRelative(1.02f, 2.47f)
                    reflectiveQuadToRelative(2.48f, 1.03f)
                    close()
                    moveTo(12f, 12f)
                    close()
                }
            }.build()
            return _settings!!
        }

    val LteMobiledataBadge: ImageVector
        get() {
            if (_lteMobiledataBadge != null) return _lteMobiledataBadge!!
            _lteMobiledataBadge = ImageVector.Builder(
                name = "lte_mobiledata_badge",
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
                    moveTo(3.07f, 21.2f)
                    quadToRelative(-0.94f, 0f, -1.61f, -0.67f)
                    reflectiveQuadTo(0.8f, 18.93f)
                    verticalLineTo(5.07f)
                    quadTo(0.8f, 4.13f, 1.46f, 3.46f)
                    reflectiveQuadTo(3.07f, 2.8f)
                    horizontalLineTo(20.93f)
                    quadToRelative(0.94f, 0f, 1.61f, 0.67f)
                    reflectiveQuadTo(23.2f, 5.07f)
                    verticalLineTo(18.93f)
                    quadToRelative(0f, 0.94f, -0.67f, 1.61f)
                    reflectiveQuadTo(20.93f, 21.2f)
                    horizontalLineTo(3.07f)
                    close()
                    moveToRelative(0f, -2.28f)
                    horizontalLineTo(20.93f)
                    verticalLineTo(5.07f)
                    horizontalLineTo(3.07f)
                    verticalLineTo(18.93f)
                    close()
                    moveToRelative(0f, 0f)
                    verticalLineTo(5.07f)
                    verticalLineTo(18.93f)
                    close()
                    moveToRelative(1f, -2.84f)
                    horizontalLineTo(8.98f)
                    verticalLineTo(14f)
                    horizontalLineTo(6.16f)
                    verticalLineTo(7.91f)
                    horizontalLineTo(4.07f)
                    verticalLineToRelative(8.18f)
                    close()
                    moveToRelative(5.91f, 0f)
                    horizontalLineToRelative(2.1f)
                    verticalLineTo(10f)
                    horizontalLineToRelative(1.88f)
                    verticalLineTo(7.91f)
                    horizontalLineTo(8.04f)
                    verticalLineTo(10f)
                    horizontalLineTo(9.98f)
                    verticalLineToRelative(6.09f)
                    close()
                    moveToRelative(4.98f, 0f)
                    horizontalLineToRelative(4.97f)
                    verticalLineTo(14f)
                    horizontalLineTo(17.05f)
                    verticalLineTo(13f)
                    horizontalLineToRelative(1.88f)
                    verticalLineTo(11f)
                    horizontalLineTo(17.05f)
                    verticalLineTo(10f)
                    horizontalLineToRelative(2.88f)
                    verticalLineTo(7.91f)
                    horizontalLineTo(14.96f)
                    verticalLineToRelative(8.18f)
                    close()
                }
            }.build()
            return _lteMobiledataBadge!!
        }

    val Counter4: ImageVector
        get() {
            if (_counter4 != null) return _counter4!!
            _counter4 = ImageVector.Builder(
                name = "counter_4",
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
                    moveTo(12f, 12f)
                    close()
                    moveToRelative(1f, 5f)
                    horizontalLineToRelative(2.09f)
                    verticalLineTo(7f)
                    horizontalLineTo(13f)
                    verticalLineToRelative(3.95f)
                    horizontalLineTo(11f)
                    verticalLineTo(7f)
                    horizontalLineTo(8.91f)
                    verticalLineToRelative(6.05f)
                    horizontalLineTo(13f)
                    verticalLineTo(17f)
                    close()
                }
            }.build()
            return _counter4!!
        }

    val Counter6: ImageVector
        get() {
            if (_counter6 != null) return _counter6!!
            _counter6 = ImageVector.Builder(
                name = "counter_6",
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
                    moveTo(12f, 12f)
                    close()
                    moveToRelative(-1f, 5f)
                    horizontalLineToRelative(2f)
                    quadToRelative(0.89f, 0f, 1.49f, -0.6f)
                    reflectiveQuadToRelative(0.6f, -1.49f)
                    verticalLineTo(13.05f)
                    quadToRelative(0f, -0.89f, -0.6f, -1.49f)
                    reflectiveQuadTo(13f, 10.95f)
                    horizontalLineTo(11f)
                    verticalLineTo(9.09f)
                    horizontalLineToRelative(3.09f)
                    verticalLineTo(7f)
                    horizontalLineTo(11f)
                    quadTo(10.11f, 7f, 9.51f, 7.6f)
                    reflectiveQuadTo(8.91f, 9.09f)
                    verticalLineToRelative(5.82f)
                    quadToRelative(0f, 0.89f, 0.6f, 1.49f)
                    reflectiveQuadTo(11f, 17f)
                    close()
                    moveToRelative(0f, -3.95f)
                    horizontalLineToRelative(2f)
                    verticalLineToRelative(1.86f)
                    horizontalLineTo(11f)
                    verticalLineTo(13.05f)
                    close()
                }
            }.build()
            return _counter6!!
        }

    val DeliveryTruckSpeed: ImageVector
        get() {
            if (_deliveryTruckSpeed != null) return _deliveryTruckSpeed!!
            _deliveryTruckSpeed = ImageVector.Builder(
                name = "delivery_truck_speed",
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
                    moveTo(4.71f, 19.53f)
                    quadTo(3.8f, 18.61f, 3.8f, 17.3f)
                    horizontalLineTo(1.24f)
                    lineTo(1.76f, 15.03f)
                    horizontalLineTo(4.83f)
                    quadTo(5.25f, 14.62f, 5.79f, 14.39f)
                    reflectiveQuadTo(6.93f, 14.17f)
                    reflectiveQuadToRelative(1.15f, 0.23f)
                    reflectiveQuadToRelative(0.95f, 0.64f)
                    horizontalLineToRelative(4.22f)
                    lineToRelative(2.14f, -9.2f)
                    horizontalLineTo(4.44f)
                    lineTo(4.55f, 5.35f)
                    quadTo(4.72f, 4.55f, 5.33f, 4.06f)
                    reflectiveQuadTo(6.77f, 3.56f)
                    horizontalLineTo(18.23f)
                    lineToRelative(-0.99f, 4.3f)
                    horizontalLineToRelative(2.92f)
                    lineToRelative(3.08f, 4.1f)
                    lineTo(22.16f, 17.3f)
                    horizontalLineTo(20.07f)
                    quadToRelative(0f, 1.31f, -0.91f, 2.22f)
                    reflectiveQuadToRelative(-2.22f, 0.92f)
                    reflectiveQuadTo(14.71f, 19.53f)
                    reflectiveQuadTo(13.8f, 17.3f)
                    horizontalLineTo(10.07f)
                    quadToRelative(0f, 1.31f, -0.91f, 2.22f)
                    reflectiveQuadTo(6.93f, 20.44f)
                    reflectiveQuadTo(4.71f, 19.53f)
                    close()
                    moveToRelative(11.34f, -6.5f)
                    horizontalLineToRelative(4.59f)
                    lineToRelative(0.12f, -0.57f)
                    lineTo(19.02f, 10.14f)
                    horizontalLineToRelative(-2.3f)
                    lineToRelative(-0.68f, 2.89f)
                    close()
                    moveTo(15.34f, 6f)
                    lineTo(15.39f, 5.83f)
                    lineToRelative(-2.14f, 9.2f)
                    lineToRelative(0.04f, -0.17f)
                    lineToRelative(0.89f, -3.83f)
                    lineTo(15.34f, 6f)
                    close()
                    moveToRelative(-15f, 7.48f)
                    lineTo(0.91f, 11.21f)
                    horizontalLineTo(6.69f)
                    lineTo(6.13f, 13.48f)
                    horizontalLineTo(0.34f)
                    close()
                    moveToRelative(2f, -3.83f)
                    lineTo(2.91f, 7.38f)
                    horizontalLineTo(9.69f)
                    lineTo(9.13f, 9.65f)
                    horizontalLineTo(2.34f)
                    close()
                    moveToRelative(4.59f, 8.52f)
                    quadToRelative(0.37f, 0f, 0.61f, -0.25f)
                    reflectiveQuadTo(7.8f, 17.31f)
                    reflectiveQuadTo(7.55f, 16.69f)
                    reflectiveQuadTo(6.94f, 16.44f)
                    reflectiveQuadTo(6.32f, 16.69f)
                    reflectiveQuadTo(6.07f, 17.3f)
                    reflectiveQuadToRelative(0.25f, 0.61f)
                    reflectiveQuadToRelative(0.61f, 0.25f)
                    close()
                    moveToRelative(10f, 0f)
                    quadToRelative(0.37f, 0f, 0.61f, -0.25f)
                    reflectiveQuadTo(17.8f, 17.31f)
                    reflectiveQuadTo(17.55f, 16.69f)
                    reflectiveQuadTo(16.94f, 16.44f)
                    reflectiveQuadToRelative(-0.61f, 0.25f)
                    reflectiveQuadTo(16.07f, 17.3f)
                    reflectiveQuadToRelative(0.25f, 0.61f)
                    reflectiveQuadToRelative(0.61f, 0.25f)
                    close()
                }
            }.build()
            return _deliveryTruckSpeed!!
        }
}

private var _devices: ImageVector? = null
private var _counter4: ImageVector? = null
private var _counter6: ImageVector? = null
private var _deliveryTruckSpeed: ImageVector? = null
private var _graph3: ImageVector? = null
private var _idCard: ImageVector? = null
private var _nestWifiPoint: ImageVector? = null
private var _settings: ImageVector? = null
private var _lteMobiledataBadge: ImageVector? = null
