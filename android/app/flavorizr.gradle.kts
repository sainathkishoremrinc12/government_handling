import com.android.build.gradle.AppExtension

val android = project.extensions.getByType(AppExtension::class.java)

android.apply {
    flavorDimensions("flavor-type")

    productFlavors {
        create("dev") {
            dimension = "flavor-type"
            applicationId = "com.koka.grievance.dev"
            resValue(type = "string", name = "app_name", value = "TN NUGARVOR Dev")
        }
        create("prod") {
            dimension = "flavor-type"
            applicationId = "com.koka.grievance"
            resValue(type = "string", name = "app_name", value = "TN NUGARVOR")
        }
        create("demo") {
            dimension = "flavor-type"
            applicationId = "com.koka.grievance.demo"
            resValue(type = "string", name = "app_name", value = "TN NUGARVOR Demo")
        }
    }
}