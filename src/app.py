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


@app.route('/api/payment/<payment_id>/refund', methods=['POST'])
def refund_payment(payment_id):
    """
    Refund a payment

    NEW FEATURE: Process refunds through payment gateway
    """
    data = request.get_json()
    refund_amount = data.get('amount')

    try:
        # ❌ ISSUE: No timeout parameter (SRE check should catch this!)
        response = requests.post(
            f'https://payment-gateway.example.com/refund/{payment_id}',
            json={'amount': refund_amount}
        )
        return jsonify(response.json()), response.status_code
    except Exception as e:
        logger.error(f"Refund failed: {str(e)}")
        return jsonify({"error": "Refund processing failed"}), 500


@app.route('/api/user/<user_id>')
def get_user(user_id):
    """Get user details"""
    # TODO: Connect to user service
    return jsonify({"user_id": user_id, "status": "active"}), 200


if __name__ == '__main__':
    port = int(os.environ.get('PORT', 5000))
    app.run(host='0.0.0.0', port=port)
