package com.cursosapp.core.network

import com.cursosapp.core.models.ActivityItem
import com.cursosapp.core.models.AuthResponse
import com.cursosapp.core.models.CreateActivityRequest
import com.cursosapp.core.models.LoginRequest
import com.cursosapp.core.models.SignupRequest
import retrofit2.http.Body
import retrofit2.http.GET
import retrofit2.http.Header
import retrofit2.http.POST

interface ApiService {
    @POST("auth/login")
    suspend fun login(@Body request: LoginRequest): AuthResponse

    @POST("auth/signup")
    suspend fun signup(@Body request: SignupRequest): AuthResponse

    @GET("activities")
    suspend fun fetchActivities(@Header("Authorization") token: String): List<ActivityItem>

    @POST("activities")
    suspend fun createActivity(
        @Header("Authorization") token: String,
        @Body request: CreateActivityRequest,
    ): ActivityItem
}
