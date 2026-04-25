package com.cursosapp.features.activities

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.cursosapp.core.models.ActivityItem
import com.cursosapp.core.models.CreateActivityRequest
import com.cursosapp.core.network.ApiClient

data class ActivitiesUiState(
    val items: List<ActivityItem> = emptyList(),
    val isLoading: Boolean = false,
    val errorMessage: String? = null,
)

class ActivitiesViewModel(private val apiClient: ApiClient) {
    var state by mutableStateOf(ActivitiesUiState())
        private set

    suspend fun load(token: String) {
        state = state.copy(isLoading = true, errorMessage = null)
        state = try {
            state.copy(
                isLoading = false,
                items = apiClient.fetchActivities(token),
            )
        } catch (error: Exception) {
            state.copy(isLoading = false, errorMessage = error.message ?: "Unable to load activities")
        }
    }

    suspend fun create(token: String, request: CreateActivityRequest) {
        state = state.copy(errorMessage = null)
        state = try {
            apiClient.createActivity(token, request)
            state.copy(items = apiClient.fetchActivities(token))
        } catch (error: Exception) {
            state.copy(errorMessage = error.message ?: "Unable to create activity")
        }
    }
}
