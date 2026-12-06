allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
// Ensure Android library plugin modules (e.g., file_picker) compile against at
// least SDK 36 without overriding the :app module's flutter.compileSdkVersion.
subprojects {
    if (name != "app") {
        val forceCompileSdk: Project.() -> Unit = {
            extensions.findByType(com.android.build.gradle.BaseExtension::class.java)?.let { ext ->
                val current = ext.compileSdkVersion?.removePrefix("android-")?.toIntOrNull() ?: 0
                if (current < 36) {
                    ext.compileSdkVersion(36)
                }
            }
        }
        if (state.executed) forceCompileSdk() else afterEvaluate { forceCompileSdk() }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
