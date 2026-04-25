package com.cursosapp.features.home

import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import com.cursosapp.core.models.CreateActivityRequest
import com.cursosapp.core.network.NetworkModule
import com.cursosapp.features.activities.ActivitiesScreen
import com.cursosapp.features.activities.ActivitiesViewModel
import com.cursosapp.features.auth.AuthScreen
import com.cursosapp.features.auth.AuthViewModel

@Composable
fun AppRoot() {
    val scope = rememberCoroutineScope()
    val apiClient = remember { NetworkModule.createApiClient() }
    val authViewModel = remember { AuthViewModel(apiClient) }
    val activitiesViewModel = remember { ActivitiesViewModel(apiClient) }
    var token by remember { mutableStateOf<String?>(null) }

    if (token == null) {
        AuthScreen(
            state = authViewModel.state,
            scope = scope,
            onSubmit = { email, password, name, isLogin ->
                authViewModel.updateForm(email, password, name, isLogin)
                authViewModel.submit()
                token = authViewModel.state.session?.token
            },
        )
        return
    }

    LaunchedEffect(token) {
        activitiesViewModel.load(token!!)
    }

    ActivitiesScreen(
        state = activitiesViewModel.state,
        scope = scope,
        onLoad = { activitiesViewModel.load(token!!) },
        onCreate = { request: CreateActivityRequest ->
            activitiesViewModel.create(token!!, request)
        },
        onLogout = { token = null },
    )
}
