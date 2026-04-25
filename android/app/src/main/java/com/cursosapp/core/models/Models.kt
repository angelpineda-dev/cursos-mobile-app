package com.cursosapp.core.models

data class UserProfile(
    val id: String,
    val email: String,
    val name: String?,
    val timezone: String,
)

data class AuthResponse(
    val token: String,
    val user: UserProfile,
)

data class LoginRequest(
    val email: String,
    val password: String,
)

data class SignupRequest(
    val email: String,
    val password: String,
    val name: String,
)

data class ActivityItem(
    val id: String,
    val title: String,
    val durationMin: Int,
    val notes: String?,
    val date: String,
    val categoryId: String?,
)

data class CreateActivityRequest(
    val title: String,
    val durationMin: Int,
    val notes: String?,
    val date: String,
    val categoryId: String?,
)
