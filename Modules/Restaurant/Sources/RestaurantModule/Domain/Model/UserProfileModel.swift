import Foundation

public struct UserProfileModel: Equatable {
    public let name: String
    public let role: String
    public let bio: String
    public let email: String
    public let githubURL: String
    public let linkedinURL: String
    public let photoAssetName: String

    public init(
        name: String,
        role: String,
        bio: String,
        email: String,
        githubURL: String,
        linkedinURL: String,
        photoAssetName: String
    ) {
        self.name = name
        self.role = role
        self.bio = bio
        self.email = email
        self.githubURL = githubURL
        self.linkedinURL = linkedinURL
        self.photoAssetName = photoAssetName
    }

    public static let defaultProfile = UserProfileModel(
        name: "M. Ariel Afriza",
        role: "iOS Developer",
        bio: "Menyulap kode Swift yang bersih dan desain Apple HIG menjadi aplikasi iOS yang nyaman dipakai. "
            + "Selalu penasaran, terus belajar, dan tak pernah menolak rekomendasi tempat makan enak.",
        email: "arielafriza88@gmail.com",
        githubURL: "https://github.com/Rea1kah2",
        linkedinURL: "https://www.linkedin.com/in/muhammad-ariel-afriza-b8a7632b7",
        photoAssetName: "ProfilePhoto"
    )
}
