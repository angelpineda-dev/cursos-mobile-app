package com.cursosapp.core.network

import com.cursosapp.core.models.ActivityItem
import com.cursosapp.core.models.AuthResponse
import com.cursosapp.core.models.CreateActivityRequest

/**
 * Android API contract aligned with backend endpoints.
 * Hook this to Retrofit/Ktor in Android Studio project setup.
 */
interface ApiClient {
    suspend fun login(email: String, password: String): AuthResponse
    suspend fun signup(email: String, password: String, name: String): AuthResponse
    suspend fun fetchActivities(token: String): List<ActivityItem>
    suspend fun createActivity(token: String, request: CreateActivityRequest): ActivityItem
}
