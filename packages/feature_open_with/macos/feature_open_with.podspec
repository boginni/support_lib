Pod::Spec.new do |s|
  s.name             = 'feature_open_with'
  s.version          = '0.1.0'
  s.summary          = 'Files and folders opened with the app from Finder.'
  s.homepage         = 'https://example.com/feature_open_with'
  s.license          = { :type => 'Proprietary', :file => '../LICENSE' }
  s.author           = { 'feature_support_lib' => 'none' }
  s.source           = { :path => '.' }
  s.source_files     = 'feature_open_with/Sources/feature_open_with/**/*.swift'
  s.dependency 'FlutterMacOS'
  s.platform = :osx, '10.15'
  s.swift_version = '5.0'
end
