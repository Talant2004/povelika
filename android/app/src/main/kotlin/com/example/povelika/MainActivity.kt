package com.example.povelika

import android.os.Bundle
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.IOException

// Импорты для DJI Thermal SDK (заглушки)
// import dji.thermal.sdk.ThermalImage
// import dji.thermal.sdk.ThermalImageReader

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.povelika/thermal"
    private val TAG = "PovelikaThermal"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "analyzeRjpegForCuscuta" -> {
                    val filePath = call.argument<String>("filePath")
                    if (filePath != null) {
                        analyzeRjpegFile(filePath, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "File path is required", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun analyzeRjpegFile(filePath: String, result: MethodChannel.Result) {
        try {
            Log.d(TAG, "Начинаем анализ R-JPEG файла: $filePath")
            
            val file = File(filePath)
            if (!file.exists()) {
                result.error("FILE_NOT_FOUND", "Файл не найден: $filePath", null)
                return
            }

            // В реальном проекте здесь будет использование DJI Thermal SDK
            // val thermalImage = ThermalImageReader.read(file)
            // val baseTemp = thermalImage.getBaseTemperature()
            
            // Пока создаем тестовые данные для демонстрации
            val analysisResult = createTestAnalysisResult(filePath)
            
            Log.d(TAG, "Анализ завершен. Найдено ${analysisResult["zones"]} зон")
            result.success(analysisResult)
            
        } catch (e: Exception) {
            Log.e(TAG, "Ошибка анализа R-JPEG: ${e.message}", e)
            result.error("ANALYSIS_ERROR", "Ошибка анализа: ${e.message}", null)
        }
    }

    private fun createTestAnalysisResult(filePath: String): Map<String, Any> {
        // Тестовые данные для демонстрации
        val baseTemp = 22.0
        val width = 640
        val height = 512
        val blockSize = 20
        val stepSize = 20
        
        val zones = mutableListOf<Map<String, Any>>()
        val random = java.util.Random(System.currentTimeMillis())
        
        // Генерируем 3-7 случайных зон с подозрением на повилику
        val numZones = 3 + random.nextInt(5)
        
        for (i in 1..numZones) {
            val x = (random.nextInt(width / stepSize) * stepSize).coerceAtMost(width - blockSize)
            val y = (random.nextInt(height / stepSize) * stepSize).coerceAtMost(height - blockSize)
            val tempDiff = 1.0 + random.nextDouble() * 2.0 // 1-3°C разница
            val temperature = baseTemp + tempDiff
            
            zones.add(mapOf(
                "x" to x,
                "y" to y,
                "width" to blockSize,
                "height" to blockSize,
                "temperature" to temperature,
                "difference" to tempDiff,
                "notes" to "Подозрение на повилику (кускуту)"
            ))
        }
        
        Log.d(TAG, "Найдено ${zones.size} зон с подозрением на повилику")
        
        return mapOf(
            "baseTemp" to baseTemp,
            "width" to width,
            "height" to height,
            "zones" to zones
        )
    }

    // Реальный метод для работы с DJI Thermal SDK (закомментирован)
    /*
    private fun analyzeWithThermalSDK(file: File): Map<String, Any> {
        try {
            val thermalImage = ThermalImageReader.read(file)
            val baseTemp = thermalImage.getBaseTemperature()
            val width = thermalImage.getWidth()
            val height = thermalImage.getHeight()
            
            val zones = mutableListOf<Map<String, Any>>()
            val blockSize = 20
            val stepSize = 20
            
            // Анализируем изображение блоками 20x20 пикселей
            for (y in 0 until height step stepSize) {
                for (x in 0 until width step stepSize) {
                    val blockWidth = minOf(blockSize, width - x)
                    val blockHeight = minOf(blockSize, height - y)
                    
                    val avgTemp = calculateBlockAverage(thermalImage, x, y, blockWidth, blockHeight)
                    val diff = avgTemp - baseTemp
                    
                    // Ищем зоны с аномалиями 1-3°C (подозрение на повилику)
                    if (diff >= 1.0 && diff <= 3.0) {
                        zones.add(mapOf(
                            "x" to x,
                            "y" to y,
                            "width" to blockWidth,
                            "height" to blockHeight,
                            "temperature" to avgTemp,
                            "difference" to diff,
                            "notes" to "Подозрение на повилику (кускуту)"
                        ))
                    }
                }
            }
            
            return mapOf(
                "baseTemp" to baseTemp,
                "width" to width,
                "height" to height,
                "zones" to zones
            )
            
        } catch (e: Exception) {
            Log.e(TAG, "Ошибка работы с DJI Thermal SDK: ${e.message}", e)
            throw e
        }
    }
    
    private fun calculateBlockAverage(thermalImage: ThermalImage, startX: Int, startY: Int, width: Int, height: Int): Double {
        var sum = 0.0
        var count = 0
        
        for (y in startY until startY + height) {
            for (x in startX until startX + width) {
                val temp = thermalImage.getTemperatureAt(x, y)
                if (temp > 0) { // Проверяем валидность температуры
                    sum += temp
                    count++
                }
            }
        }
        
        return if (count > 0) sum / count else 0.0
    }
    */
}