allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val customBuildDir: File = file("../../build")
rootProject.layout.buildDirectory.set(customBuildDir)

subprojects {
    val customSubprojectBuildDir: File = customBuildDir.resolve(project.name)
    layout.buildDirectory.set(customSubprojectBuildDir)
}

subprojects {
    evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
