# Uncomment the next line to define a global platform for your project
platform :ios, '9.0'

target 'mts Meet Serbia' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for mts Meet Serbia
  pod 'SwiftyGif'
  pod 'iProgressHUD', '~> 1.1.1'
  pod 'SCLAlertView'
  pod 'MobileVLCKit'



  target 'mts Meet SerbiaTests' do
    inherit! :search_paths
    # Pods for testing
  end

  target 'mts Meet SerbiaUITests' do
    # Pods for testing
  end
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
    end
  end
end
