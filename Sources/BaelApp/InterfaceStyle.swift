import SwiftUI
import BaelCore

/// Shared desktop layout; all fields and actions remain native macOS controls.
struct WorkPanel<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        content.padding(18).frame(maxWidth:.infinity,alignment:.leading)
            .background(Color(nsColor:.textBackgroundColor),in:RoundedRectangle(cornerRadius:12))
            .overlay {RoundedRectangle(cornerRadius:12).strokeBorder(Color(nsColor:.separatorColor).opacity(0.45),lineWidth:0.5)}
    }
}
struct PageHeading: View {
    let title: String
    var subtitle: String = ""
    var body: some View {
        VStack(alignment:.leading,spacing:6) {
            Text(title).font(.system(size:25,weight:.semibold)).tracking(-0.4)
            if !subtitle.isEmpty {Text(subtitle).foregroundStyle(Brand.secondary).fixedSize(horizontal:false,vertical:true)}
        }.frame(maxWidth:.infinity,alignment:.leading)
    }
}
struct SettingLine<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content
    var body: some View {
        HStack(alignment:.center,spacing:20) {
            Text(title)
            Spacer(minLength:10)
            content
        }.frame(minHeight:30)
    }
}
enum OptionsSection: String, CaseIterable, Identifiable {
    case general="General", projects="Proyectos", security="Seguridad", retention="Conservación", about="Acerca de"
    var id: String {rawValue}
}
