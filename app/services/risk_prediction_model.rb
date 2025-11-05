# app/models/risk_prediction_model.rb
class RiskPredictionModel
  class << self
    def predict(features)
      ensemble_prediction(features)
    end

    private

    def ensemble_prediction(features)
      xgboost_score = xgboost_predict(features)
      isolation_forest_score = isolation_forest_predict(features)
      rule_based_score = rule_based_predict(features)
      
      weights = { xgboost: 0.6, isolation_forest: 0.3, rules: 0.1 }
      weighted_score = (xgboost_score * weights[:xgboost] + 
                       isolation_forest_score * weights[:isolation_forest] + 
                       rule_based_score * weights[:rules])
      
      weighted_score.round(3)
    end

    def xgboost_predict(features)
      normalized_features = normalize_features(features)
      
      score = 0.0
      score += normalized_features[:ip_velocity] * 0.25
      score += normalized_features[:device_consistency] * 0.20
      score += normalized_features[:browsing_sequence_anomaly] * 0.15
      score += normalized_features[:unusual_quantity] * 0.15
      score += normalized_features[:login_anomaly] * 0.10
      score += normalized_features[:cart_total] * 0.10
      score += normalized_features[:hour_of_day] * 0.05
      
      sigmoid(score)
    end

    def isolation_forest_predict(features)
      anomalies_detected = 0
      
      anomalies_detected += 1 if features[:browsing_speed_deviation] > 0.8
      anomalies_detected += 1 if features[:device_consistency] > 0.7
      anomalies_detected += 1 if features[:ip_velocity] > 0.6
      anomalies_detected += 1 if features[:usual_login_time] == 1
      
      anomaly_ratio = anomalies_detected.to_f / 4.0
      anomaly_ratio
    end

    def rule_based_predict(features)
      score = 0.0
      
      score += 0.8 if features[:ip_velocity] > 0.7
      score += 0.6 if features[:device_consistency] > 0.8
      score += 0.5 if features[:unusual_quantity] > 0.5
      score += 0.4 if features[:browsing_sequence_anomaly] > 0.7
      score += 0.3 if features[:cart_total] > 500.00
      score += 0.2 if features[:hour_of_day] < 6
      
      [score, 1.0].min
    end

    def normalize_features(features)
      normalized = {}
      
      features.each do |key, value|
        case key
        when :browsing_speed
          normalized[key] = [value / 10.0, 1.0].min
        when :cart_total
          normalized[key] = [value / 1000.0, 1.0].min
        when :hour_of_day
          normalized[key] = value / 24.0
        when :day_of_week
          normalized[key] = value / 7.0
        else
          normalized[key] = value.to_f
        end
      end
      
      normalized
    end

    def sigmoid(x)
      1.0 / (1.0 + Math.exp(-x))
    end
  end
end