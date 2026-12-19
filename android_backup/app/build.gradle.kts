allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Paksa semua plugin library (termasuk file_picker) dikompilasi dengan API 36
subprojects {
    afterEvaluate {
        extensions.findByType(com.android.build.gradle.LibraryExtension::class.java)
            ?.compileSdk = 36
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}