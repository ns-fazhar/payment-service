"""
Payment Service API
A sample microservice demonstrating SRE checks integration
"""
import os
import logging
from flask import Flask, jsonify, request
import requests

app = Flask(__name__)

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)


@app.route('/health')
def health():
    """Basic health check endpoint"""
    return jsonify({"status": "ok"}), 200


@app.route('/api/payment', methods=['POST'])
def process_payment():
    """
    Process payment - calls external payment gateway

    ISSUES (intentional for demo):
    - No timeout on requests.post()
    - No circuit breaker
    - No readiness endpoint
    """
    data = request.get_json()

    try:
        # ❌ ISSUE: No timeout parameter
        response = requests.post(
            'https://payment-gateway.example.com/process',
            json=data
        )
        return jsonify(response.json()), response.status_code
    except Exception as e:
        logger.error(f"Payment failed: {str(e)}")
        return jsonify({"error": "Payment processing failed"}), 500


@app.route('/api/payment/<payment_id>', methods=['GET'])
def get_payment(payment_id):
    """Get payment status"""

    try:
        # ❌ ISSUE: No timeout here either
        response = requests.get(
            f'https://payment-gateway.example.com/status/{payment_id}'
        )
        return jsonify(response.json()), response.status_code
    except Exception as e:
        logger.error(f"Failed to get payment: {str(e)}")
        return jsonify({"error": "Failed to retrieve payment"}), 500


@app.route('/api/user/<user_id>')
def get_user(user_id):
    """Get user details"""
    # TODO: Connect to user service
    return jsonify({"user_id": user_id, "status": "active"}), 200


@app.route('/api/refund', methods=['POST'])
def process_refund():
    """
    Process payment refund - NEW FEATURE

    NOTE: This is a new feature that demonstrates NPI checks
    Issues intentionally included:
    - No feature flag (direct rollout)
    - SQL injection vulnerability
    - No timeout on external call
    """
    data = request.get_json()
    payment_id = request.args.get('payment_id')

    # ❌ CRITICAL: SQL Injection vulnerability (NPI check should catch this)
    query = f"SELECT * FROM payments WHERE id = '{payment_id}'"

    # ❌ ISSUE: No feature flag for safe rollout (NPI check should catch this)
    # ❌ ISSUE: No timeout on external call
    try:
        response = requests.post(
            'https://payment-gateway.example.com/refund',
            json=data
        )
        logger.info(f"Refund processed for payment: {payment_id}")
        return jsonify(response.json()), response.status_code
    except Exception as e:
        logger.error(f"Refund failed: {str(e)}")
        return jsonify({"error": "Refund processing failed"}), 500


if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    app.run(host='0.0.0.0', port=port)
