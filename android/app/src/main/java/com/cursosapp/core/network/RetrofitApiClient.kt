package com.cursosapp.core.network

import com.cursosapp.core.models.ActivityItem
import com.cursosapp.core.models.AuthResponse
import com.cursosapp.core.models.CreateActivityRequest
import com.cursosapp.core.models.LoginRequest
import com.cursosapp.core.models.SignupRequest

class RetrofitApiClient(
    private val service: ApiService,
) : ApiClient {
    override suspend fun login(email: String, password: String): AuthResponse =
        service.login(LoginRequest(email = email, password = password))

    override suspend fun signup(email: String, password: String, name: String): AuthResponse =
        service.signup(SignupRequest(email = email, password = password, name = name))

    override suspend fun fetchActivities(token: String): List<ActivityItem> =
        service.fetchActivities("Bearer $token")

    override suspend fun createActivity(token: String, request: CreateActivityRequest): ActivityItem =
        service.createActivity("Bearer $token", request)
}
