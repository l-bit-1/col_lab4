Rails.application.routes.draw do
  root "home#index"

  resource :session, only: [ :new, :create, :destroy ]

  get "search", to: "search#index", as: :global_search

  resource :account, only: [ :show ] do
    patch :password, action: :update_password
  end

  resources :users, only: [ :index, :new, :create, :destroy ] do
    collection do
      post :generate_missing_student_accounts
    end
  end

  get "reports", to: "reports#index", as: :reports
  get "reports/payroll", to: "reports#payroll", as: :payroll_reports

  resources :activity_logs, only: [ :index ]

  get "schedules", to: "schedules#index", as: :schedules

  resources :laboratories
  resources :classlists do
    member do
      patch :update_grade
      patch :transfer
    end
  end
  resources :sections do
    member do
      post :bulk_enroll
      patch :batch_grades
      get :export
      get :attendance
    end
  end
  resources :subjects
  resources :departments

  resources :students do
    collection do
      get :search
      get :export
      post :import
    end

    member do
      post :create_account
      post :reset_password
      get :cor
      get :grades
      get :calendar
    end
  end

  resources :teachers do
    collection do
      get :search
    end
  end
end
