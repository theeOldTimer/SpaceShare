// 1. Plugins block - Define versions once. Use 'apply false' for the root project.
plugins {
    id("com.android.application") version "8.11.1" apply false
    id("com.android.library") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "1.8.22" apply false
    id("com.google.gms.google-services") version "4.3.15" apply false
}

// 2. Repositories block - Centralized location for libraries
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 3. Build Directory configuration (Optimized Flutter setup)
val newBuildDir: Directory = rootProject.layout.buildDirectory
    .dir("../../build")
    .get()

rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

// 4. Clean task - Standard task for 'flutter clean'
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}