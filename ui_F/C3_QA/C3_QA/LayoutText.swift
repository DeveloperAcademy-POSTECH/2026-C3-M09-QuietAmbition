//
//  Untitled.swift
//  C3_layoutView
//
//  Created by unsistty on 5/31/26.
//
import SwiftUI

struct LayoutText: View {
    @State private var selectedLayoutIndex = 0
    @Environment(\.dismiss) private var dismiss
    @State private var diaryText = ""
    @FocusState private var isDiaryTextFocused: Bool
    let selectedImageName: String
    
    var body: some View {
        NavigationStack {
            VStack {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundStyle(.white)
                    }
                    
                    Spacer()
                    
                    Text("기록 작성")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    
                    Spacer()
                    
                    Color.clear
                        .frame(width: 24, height: 24)
                }
                .padding(.horizontal)
                .padding(.top, 8)
                ZStack(alignment: .topTrailing) {
                    Image(selectedImageName)
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: isDiaryTextFocused ? 210 : 270,
                            height: isDiaryTextFocused ? 300 : 380
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white, lineWidth: 5)
                        .frame(
                            width: isDiaryTextFocused ? 210 : 270,
                            height: isDiaryTextFocused ? 300 : 380
                        )
                    
                    NavigationLink {
                        EditView()
                    } label: {
                        Text("편집")
                            .font(.headline)
                        // .fontWeight(.bold)
                            .foregroundStyle(.white)
                            .frame(maxWidth: 80)
                            .frame(height: 44)
                            .background(Color.black.opacity(0.6))
                            .clipShape(Capsule())
                    }
                    .padding(.top, 16)
                    .padding(.trailing, 16)
                    
                    
                }
                .padding(20)
                
                HStack(spacing: 30) {
                    TextField(
                        "",
                        text: $diaryText,
                        prompt: Text("(선택)오늘의 기록을 입력하세요")
                            .foregroundStyle(.white)
                    )
                    .foregroundStyle(.white)
                    .focused($isDiaryTextFocused)
                }
                .padding(.horizontal, 40)
                
                Spacer()
                
                NavigationLink {
                    DetailView()
                } label: {
                    Text("완성하기")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color.white)
                        .clipShape(Capsule())
                }
                .padding(.horizontal, 24)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.black)
            .animation(.easeInOut(duration: 0.25), value: isDiaryTextFocused)
            .navigationBarBackButtonHidden(true)
        }
    }
}
